#!/usr/bin/env bash
# Regression test for tests/security_scan.sh: each case must be detected (1) or pass clean (0).
# Runs in a temporary copy of the repository; the working tree is not touched.
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
cp -a "$SRC/." "$W/"; cd "$W" || exit 2
# Fixtures go in a role directory of their own, so the test does not depend on any
# project role and exercises the roles/ rule for exception markers.
FIXTURE="roles/_scan_selftest/selftest.yml"
mkdir -p "$(dirname "$FIXTURE")" || { echo "FAIL  cannot create fixture directory"; exit 2; }
bash tests/security_scan.sh >/dev/null 2>&1 \
  || { echo "FAIL  baseline: the scan fails on the unmodified tree; fix that first (tests/security_scan.sh)"; exit 2; }
fail=0
case_() {  # case_ <expected 0|1> <file content> <label>
  printf '%b' "$2" > "$FIXTURE" || { echo "FAIL  cannot write fixture for: $3"; exit 2; }
  if bash tests/security_scan.sh >/dev/null 2>&1; then r=0; else r=1; fi
  rm -f "$FIXTURE"
  if [ "$r" = "$1" ]; then echo "ok    $3"; else echo "FAIL  $3 (expected $1, got $r)"; fail=1; fi
}
case_ 1 "x:\n  validate_certs: false\n"                    "validate_certs false"
case_ 1 "x:\n  validate_certs: 'off'\n"                    "validate_certs 'off'"
case_ 1 "x:\n  validate_certs: f\n"                        "validate_certs f"
case_ 1 "x:\n  validate_certs: \"{{ false }}\"\n"          "validate_certs {{ false }}"
case_ 1 "- ansible.posix.selinux:\n    policy: targeted\n    state: permissive\n" "selinux permissive"
case_ 1 "- ansible.builtin.service:\n    name: fapolicyd\n    state: stopped\n"   "fapolicyd stopped"
case_ 1 "- ansible.builtin.systemd_service:\n    name: fapolicyd\n    enabled: false\n" "fapolicyd disabled"
case_ 1 "x:\n  disable_gpg_check: true\n"                  "disable_gpg_check"
case_ 1 "x:\n  sslverify: false\n"                         "sslverify false"
case_ 1 "x:\n  ansible_ssh_common_args: -o StrictHostKeyChecking=no\n" "StrictHostKeyChecking=no"
case_ 1 "cmd: curl -sk https://example.com\n"              "curl -sk"
case_ 1 "cmd: wget --no-check-certificate https://example.com\n" "wget --no-check-certificate"
case_ 1 "cmd: ansible-galaxy collection install x --ignore-certs\n" "galaxy --ignore-certs"
case_ 1 "cmd: setenforce 0\n"                               "setenforce 0"
case_ 1 "k: |\n  -----BEGIN OPENSSH PRIVATE KEY-----\n"     "private key header"
case_ 1 "x:\n  password: \"hunter2\"\n"                    "literal password"
case_ 1 "x:\n  validate_certs: false  # security-exception: ADR-9999\n" "exception marker without ADR"
case_ 0 "x:\n  validate_certs: true\n"                     "validate_certs true"
case_ 0 "x:\n  password: \"{{ vault_db_password }}\"\n"    "templated password"
case_ 0 "x:\n  token_file: /etc/example\n  vault_password_file: ~/.vp\n" "credential file paths"
case_ 0 "- ansible.builtin.service:\n    name: fapolicyd\n    state: started\n    enabled: true\n" "fapolicyd started"
case_ 0 "cmd: curl -sSfL --keepalive-time 2 https://example.com\n" "curl without -k"
touch requirements.yml
if bash tests/security_scan.sh >/dev/null 2>&1; then echo "FAIL  requirements.yml allowed"; fail=1; else echo "ok    requirements.yml rejected"; fi
rm requirements.yml
sed -i 's/ANSIBLE_HOST_KEY_CHECKING: "True"/ANSIBLE_HOST_KEY_CHECKING: "False"/' ansible-navigator.yml
if bash tests/security_scan.sh >/dev/null 2>&1; then echo "FAIL  navigator host-key False allowed"; fail=1; else echo "ok    navigator host-key False rejected"; fi
exit "$fail"

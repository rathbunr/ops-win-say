#!/usr/bin/env bash
# Local validation harness (docs/qualification/ACCEPTANCE.md, docs/STANDARD.md section 7).
# Uses whichever ansible-core / ansible-lint / yamllint are first on PATH; run once per
# supported core by activating the matching environment. No network access required.
# Project-specific scenarios come from tests/harness.env.
#
# Operations: read-only against the repository; the converge and idempotency steps write
# only under a temporary directory that is removed on exit, and only to local-connection hosts.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO" || exit 2
TEST_TMPDIR="$(mktemp -d)"; export TEST_TMPDIR
chmod 0700 "$TEST_TMPDIR"
trap 'rm -rf "$TEST_TMPDIR"' EXIT

failures=0
skipped=0
step() {  # step <label> <command...>
  local label="$1"; shift
  local log="$TEST_TMPDIR/${label// /_}.log"
  if "$@" >"$log" 2>&1; then
    printf 'PASS  %s\n' "$label"
  else
    printf 'FAIL  %s\n' "$label"; sed 's/^/      /' "$log" | tail -40
    failures=$((failures + 1))
    return 1
  fi
}
skip() {  # skip <label> <reason>
  printf 'SKIP  %s (%s)\n' "$1" "$2"
  skipped=$((skipped + 1))
}

echo "Revision:     $(git rev-parse --short HEAD 2>/dev/null || echo 'not a git checkout')"
echo "ansible-core: $(ansible --version 2>/dev/null | head -1)"
echo "ansible-lint: $(ansible-lint --version 2>/dev/null | head -1)"
echo "yamllint:     $(yamllint --version 2>/dev/null)"
echo

CONVERGE_INVENTORY="" CONVERGE_PLAYBOOK="" CONVERGE_ARGS=() NEGATIVE_TESTS=() PROJECT_TESTS=()
if [ ! -f tests/harness.env ]; then
  echo "FAIL  harness settings: tests/harness.env is missing (docs/qualification/ACCEPTANCE.md section 1)"
  exit 2
fi
# shellcheck source=harness.env
. tests/harness.env

syntax_check() {  # every playbook under playbooks/ must parse; none found is a failure
  local pb found=0
  for pb in playbooks/*.yml playbooks/*.yaml; do
    [ -f "$pb" ] || continue
    found=1
    ansible-playbook -i localhost, "$pb" --syntax-check || { echo "syntax-check failed: $pb"; return 1; }
  done
  [ "$found" -eq 1 ] || { echo "no playbooks found under playbooks/"; return 1; }
}

converge_guard() {  # the converge inventory must exist and contain only local-connection hosts
  [ -f "$CONVERGE_INVENTORY" ] || { echo "CONVERGE_INVENTORY not found: '$CONVERGE_INVENTORY' (tests/harness.env)"; return 1; }
  [ -f "$CONVERGE_PLAYBOOK" ] || { echo "CONVERGE_PLAYBOOK not found: '$CONVERGE_PLAYBOOK' (tests/harness.env)"; return 1; }
  local hosts nonlocal
  hosts="$(ansible-inventory -i "$CONVERGE_INVENTORY" --list)" || { echo "cannot parse $CONVERGE_INVENTORY"; return 1; }
  nonlocal="$(python3 -c '
import json, sys
d = json.load(sys.stdin)
hv = d.get("_meta", {}).get("hostvars", {})
names = set(hv)
for g, v in d.items():
    if isinstance(v, dict):
        names.update(v.get("hosts", []))
if not names:
    print("<no hosts>")
for h in sorted(names):
    if hv.get(h, {}).get("ansible_connection") != "local":
        print(h)
' <<<"$hosts")" || { echo "cannot evaluate $CONVERGE_INVENTORY"; return 1; }
  if [ -n "$nonlocal" ]; then
    echo "refusing to converge: hosts without ansible_connection=local in $CONVERGE_INVENTORY:"
    echo "$nonlocal"
    return 1
  fi
}

converge() {  # converge [--check]; passes only if at least one host ran and none failed
  local out
  out="$(ansible-playbook -i "$CONVERGE_INVENTORY" "$CONVERGE_PLAYBOOK" "${CONVERGE_ARGS[@]}" "$@" 2>&1)" \
    || { echo "$out"; return 1; }
  echo "$out"
  grep -Eq 'ok=[1-9][0-9]* .*unreachable=0 +failed=0' <<<"$out" \
    || { echo "no host converged (empty or unmatched inventory) or a host failed"; return 1; }
}
idempotency() {
  local out; out="$(converge 2>&1)" || { echo "$out"; return 1; }
  echo "$out"
  ! grep -Eq 'changed=[1-9]' <<<"$out" || { echo "second run reported changes: not idempotent"; return 1; }
}
run_playbooks() {  # run_playbooks <kind> <playbook...>; each must exist and pass
  local kind="$1" t; shift
  for t in "$@"; do
    [ -f "$t" ] || { echo "$kind test not found: $t (tests/harness.env)"; return 1; }
    ansible-playbook "$t" || { echo "$kind test failed: $t"; return 1; }
  done
}

step "yamllint"              yamllint --strict .
step "ansible-lint"          ansible-lint
step "security scan"         bash tests/security_scan.sh
step "security scan selftest" bash tests/security_scan_selftest.sh
step "syntax-check"          syntax_check
step "layout regression"     bash tests/layout_probe.sh "$(dirname "$(command -v ansible-playbook)")"
step "docs index and links"  ansible-playbook tests/docs_index_check.yml
step "role contract"         ansible-playbook tests/role_contract_check.yml
if [ "${#NEGATIVE_TESTS[@]}" -gt 0 ]; then
  step "negative input"      run_playbooks negative "${NEGATIVE_TESTS[@]}"
else
  skip "negative input" "NEGATIVE_TESTS empty in tests/harness.env"
fi
if [ "${#PROJECT_TESTS[@]}" -gt 0 ]; then
  step "project tests"       run_playbooks project "${PROJECT_TESTS[@]}"
else
  skip "project tests" "PROJECT_TESTS empty in tests/harness.env"
fi
if [ -n "$CONVERGE_PLAYBOOK" ]; then
  if step "converge guard"   converge_guard; then
    step "check mode"        converge --check
    step "converge"          converge
    step "idempotency"       idempotency
  else
    skip "check mode, converge, idempotency" "converge guard failed"
  fi
else
  skip "check mode, converge, idempotency" "CONVERGE_PLAYBOOK empty in tests/harness.env"
fi

echo
if [ "$failures" -eq 0 ]; then
  echo "RESULT: all checks passed ($skipped skipped)"
else
  echo "RESULT: $failures check(s) failed ($skipped skipped)"
fi
exit "$failures"

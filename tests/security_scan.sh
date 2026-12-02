#!/usr/bin/env bash
# Security scan. Implements a SUBSET of SECURITY.md section 2, plus the dependency rule in
# docs/STANDARD.md section 4.2. Keep it in step with both. ansible-lint does not cover these:
# validate_certs: false passes the production profile (Verified, ansible-lint 26.11.1).
#
# Checks:
#   1. Prohibited settings (pattern-based) in every non-Markdown file, tracked or untracked
#      but not ignored. Markdown, this script and its self-test fixtures are excluded because
#      they quote the patterns.
#   2. Required setting: ansible-navigator.yml pins ANSIBLE_HOST_KEY_CHECKING to "True".
#      ansible-runner otherwise sets it to False (Verified).
#   3. No file at an AAP project-sync auto-install path.
# Allowed exception (check 1 only): the matching line carries "security-exception: ADR-NNNN",
# docs/architecture/decisions/NNNN-*.md exists with status "Accepted (security exception)",
# and the file is not under roles/ (SECURITY.md section 5).
# Not covered: play-level become, credentials without a recognizable shape, machine
# identities, and values built at runtime. Review still applies. Read-only.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 2

Q='["'\'']?'                                                   # optional quote
FALSY="${Q}([Ff][Aa][Ll][Ss][Ee]|[Nn][Oo]|[Oo][Ff][Ff]|[Nn]|[Ff]|0)${Q}([[:space:]]|,|}|$)"
TRUTHY="${Q}([Tt][Rr][Uu][Ee]|[Yy][Ee][Ss]|[Oo][Nn]|[Yy]|1)${Q}([[:space:]]|,|}|$)"

line_patterns=(
  "(validate_certs|verify_ssl|sslverify|gpgcheck|repo_gpgcheck|host_key_checking)[[:space:]]*[:=][[:space:]]*${FALSY}"
  "validate_certs[[:space:]]*[:=][[:space:]]*${Q}\{\{[[:space:]]*[Ff]alse"
  "disable_gpg_check[[:space:]]*[:=][[:space:]]*${TRUTHY}"
  'verify[[:space:]]*=[[:space:]]*False\b'
  'StrictHostKeyChecking[[:space:]=]+no\b'
  'UserKnownHostsFile[[:space:]=]+/dev/null'
  "ANSIBLE_HOST_KEY_CHECKING[[:space:]]*[:=][[:space:]]*${FALSY}"
  'tls-verify=false'
  "(^|[[:space:]\"'])--(insecure|no-check-certificate|ignore-certs)\b"
  'curl[^#]*[[:space:]]-[a-zA-Z]*k[a-zA-Z]*\b'
  'setenforce[[:space:]]+(0|[Pp]ermissive)'
  'SELINUX=(permissive|disabled)'
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  "(^|[[:space:]])[A-Za-z0-9_]*(password|passwd|secret|api_key|token)[[:space:]]*:[[:space:]]*${Q}[^\"'{<!&*[:space:]][^\"']{3,}"
)
# Module blocks: an anchor line followed within 4 lines by a disabling state.
block_anchor=(
  '(ansible\.posix\.)?selinux:'
  'fapolicyd'
)
block_state=(
  "(state|policy)[[:space:]]*:[[:space:]]*${Q}(permissive|disabled)"
  "(state[[:space:]]*:[[:space:]]*${Q}(stopped|disabled|masked)|enabled[[:space:]]*:[[:space:]]*${FALSY}|masked[[:space:]]*:[[:space:]]*${TRUTHY})"
)

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  mapfile -t files < <(git ls-files --cached --others --exclude-standard | grep -v '\.md$' | grep -vxE 'tests/security_scan(_selftest)?\.sh')
else
  mapfile -t files < <(find . -type f ! -path './.git/*' ! -name '*.md' ! -path './tests/security_scan.sh' ! -path './tests/security_scan_selftest.sh' | sed 's#^\./##')
fi
[ "${#files[@]}" -gt 0 ] || { echo "No files to scan"; exit 2; }

found=0
report() { echo "PROHIBITED: $1"; found=1; }

exception_ok() {  # exception_ok <file> <text containing the marker>
  local adr f
  case "$1" in roles/*) return 1 ;; esac
  adr="$(grep -oE 'security-exception: ADR-[0-9]{4}' <<<"$2" | grep -oE '[0-9]{4}$')" || return 1
  for f in docs/architecture/decisions/"$adr"-*.md; do
    [ -f "$f" ] && grep -q 'Accepted (security exception)' "$f" && return 0
  done
  return 1
}

check_hit() {  # check_hit <file> <location+text>
  if grep -q 'security-exception:' <<<"$2"; then
    exception_ok "$1" "$2" && return 0
    report "$2   (invalid exception marker: ADR missing, not 'Accepted (security exception)', or file under roles/)"
  else
    report "$2"
  fi
}

for p in "${line_patterns[@]}"; do
  while IFS= read -r hit; do
    [ -n "$hit" ] && check_hit "${hit%%:*}" "$hit"
  done < <(grep -nHE -- "$p" "${files[@]}" 2>/dev/null)
done

for i in "${!block_anchor[@]}"; do
  while IFS= read -r f; do
    block="$(grep -nE -A4 -- "${block_anchor[$i]}" "$f")"
    if grep -qE -- "${block_state[$i]}" <<<"$block"; then
      check_hit "$f" "$f: '${block_anchor[$i]}' block with a disabling state: $(grep -E -- "${block_state[$i]}" <<<"$block" | head -1)"
    fi
  done < <(grep -lE -- "${block_anchor[$i]}" "${files[@]}" 2>/dev/null)
done

if [ -f ansible-navigator.yml ] && ! grep -qE "ANSIBLE_HOST_KEY_CHECKING:[[:space:]]*${Q}True" ansible-navigator.yml; then
  report "ansible-navigator.yml: ANSIBLE_HOST_KEY_CHECKING must be set to \"True\" (ansible-runner otherwise disables host-key checking)"
fi

for req in requirements.yml requirements.yaml collections/requirements.yml collections/requirements.yaml \
           roles/requirements.yml roles/requirements.yaml; do
  [ -e "$req" ] && report "$req: AAP project sync auto-installs from this path (docs/STANDARD.md section 4.2)"
done

[ "$found" -eq 0 ] && echo "No prohibited settings in ${#files[@]} files"
exit "$found"

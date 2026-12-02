#!/usr/bin/env bash
# Layout discovery regression test (docs/STANDARD.md section 4.2).
# Builds throwaway trees under a temporary directory and asserts Ansible's discovery rules
# that the repository layout depends on. Read-only against the repository and the system.
# Usage: layout_probe.sh [ansible-bin-dir]   (default: directory of ansible-playbook on PATH)
set -euo pipefail
BIN="${1:-$(dirname "$(command -v ansible-playbook)")}"
# The probe tests discovery from its own throwaway ansible.cfg files. Environment settings
# take precedence over ansible.cfg, so clear the ones that would override what is under test
# (for example, a developer's ANSIBLE_COLLECTIONS_PATH for development-only collections).
unset ANSIBLE_COLLECTIONS_PATH ANSIBLE_COLLECTIONS_PATHS ANSIBLE_ROLES_PATH ANSIBLE_INVENTORY
WORK="$(mktemp -d)"; chmod 0755 "$WORK"; trap 'rm -rf "$WORK"' EXIT
fail=0
expect() {  # expect <label> <actual> <required substring>
  if grep -qF -- "$3" <<<"$2"; then printf 'ok    %-38s %s\n' "$1" "$3"
  else printf 'FAIL  %-38s expected [%s] got [%s]\n' "$1" "$3" "$2"; fail=1; fi
}
VER="$("$BIN/ansible" --version | head -1)"

common() {  # $1 = tree root; builds roles/ and a local collection
  local R="$1"
  mkdir -p "$R/roles/demo/tasks"
  mkdir -p "$R/collections/ansible_collections/acme/probe/roles/hello/tasks"
  mkdir -p "$R/playbooks"
  cat > "$R/roles/demo/tasks/main.yml" <<'EOF'
- name: Report variable discovery
  ansible.builtin.debug:
    msg: "RESULT top_gv={{ top_gv | default('MISSING') }} inv_gv={{ inv_gv | default('MISSING') }} inv_hv={{ inv_hv | default('MISSING') }}"
EOF
  cat > "$R/collections/ansible_collections/acme/probe/roles/hello/tasks/main.yml" <<'EOF'
- name: Report collection discovery
  ansible.builtin.debug:
    msg: "RESULT collection_role=FOUND"
EOF
  printf 'namespace: acme\nname: probe\nversion: 0.0.1\nreadme: README.md\nauthors: [probe]\n' \
    > "$R/collections/ansible_collections/acme/probe/galaxy.yml"
  printf '[defaults]\ninventory = inventory/dev/hosts.yml\nroles_path = roles\ncollections_path = collections\n' > "$R/ansible.cfg"
}

play() {  # $1 = playbook path
  cat > "$1" <<'EOF'
- name: Layout discovery probe
  hosts: demo
  gather_facts: false
  roles:
    - demo
    - acme.probe.hello
EOF
}

inv() {  # $1 = inventory dir
  mkdir -p "$1"
  printf 'all:\n  children:\n    demo:\n      hosts:\n        localhost:\n          ansible_connection: local\n' > "$1/hosts.yml"
}

run() {  # $1 root, $2 subdir to run from, $3 playbook (relative to subdir); prints RESULT lines
  local out
  out="$(cd "$1/$2" && ANSIBLE_CONFIG="$1/ansible.cfg" "$BIN/ansible-playbook" "$3" 2>&1 || true)"
  grep -oE 'RESULT [^"]*|role .{0,40}was not found' <<<"$out" | tr '\n' ' '
}

echo "### $VER"

# P: layout as proposed in the initiation prompt
P="$WORK/proposed"; common "$P"; inv "$P/inventory/dev"
mkdir -p "$P/group_vars"; mkdir -p "$P/host_vars"
echo 'top_gv: FOUND' > "$P/group_vars/all.yml"
play "$P/playbooks/site.yml"
r="$(run "$P" "." "playbooks/site.yml")"
expect "root group_vars ignored (regression)" "$r" "top_gv=MISSING"

# R: vars under inventory/<env>/, playbooks/ subdir, cfg paths
R="$WORK/recommended"; common "$R"; inv "$R/inventory/dev"
mkdir -p "$R/inventory/dev/group_vars"; mkdir -p "$R/inventory/dev/host_vars"
echo 'inv_gv: FOUND' > "$R/inventory/dev/group_vars/all.yml"
echo 'inv_hv: FOUND' > "$R/inventory/dev/host_vars/localhost.yml"
play "$R/playbooks/site.yml"
for sub in . playbooks; do
  pb="playbooks/site.yml"; [ "$sub" = playbooks ] && pb="site.yml"
  r="$(run "$R" "$sub" "$pb")"
  expect "inventory group_vars (cwd=$sub)" "$r" "inv_gv=FOUND"
  expect "inventory host_vars (cwd=$sub)" "$r" "inv_hv=FOUND"
  expect "roles_path role (cwd=$sub)" "$r" "RESULT top_gv"
  expect "collections_path collection (cwd=$sub)" "$r" "collection_role=FOUND"
done

# R-nocfg: same tree, no ansible.cfg -> proves the cfg dependency
mv "$R/ansible.cfg" "$R/ansible.cfg.off"
out="$(cd "$R" && env -u ANSIBLE_CONFIG HOME="$WORK" "$BIN/ansible-playbook" -i inventory/dev/hosts.yml playbooks/site.yml 2>&1 || true)"
expect "no ansible.cfg fails closed" "$out" "was not found"
exit "$fail"

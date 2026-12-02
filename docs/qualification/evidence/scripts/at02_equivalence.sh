#!/usr/bin/env bash
# AT-02 (docs/qualification/ACCEPTANCE.md): run the pre-retrofit playbook and the current
# playbook through ansible-playbook on localhost for every original theme key, the default and an
# unknown key, and compare the voice and message that would be spoken. A TEST DOUBLE replaces
# community.windows.win_say inside a temporary directory only; nothing is spoken or installed.
# Usage: equivalence.sh <checkout> <old revision>     Read-only; writes only under mktemp -d.
set -uo pipefail
REPO="$1"; OLD="$2"; W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
MOCK="$W/mock"; D="$MOCK/ansible_collections/community/windows"
mkdir -p "$D/plugins/action" "$D/meta"
printf "requires_ansible: '>=2.16.0'\n" > "$D/meta/runtime.yml"
cat > "$D/plugins/action/win_say.py" <<'PY'
# Test double: records the arguments win_say would receive; speaks nothing.
import json, os
from ansible.plugins.action import ActionBase
class ActionModule(ActionBase):
    def run(self, tmp=None, task_vars=None):
        r = super().run(tmp, task_vars)
        rec = {"voice": self._task.args.get("voice"), "msg": self._task.args.get("msg")}
        with open(os.environ["SPEAK_LOG"], "a") as f:
            f.write(json.dumps(rec) + "\n")
        r.update(changed=False, **rec)
        return r
PY
git -C "$REPO" archive "$OLD" | tar -x -C "$W" --one-top-level=old
git -C "$REPO" archive HEAD | tar -x -C "$W" --one-top-level=new
keys="$(python3 -c "import yaml,sys;print(' '.join(yaml.safe_load(open('$W/old/playbooks/notify_greeting.yml'))[0]['vars']['greetings_library']))")"
run() {  # run <tree> [choice] -> "voice|msg" (empty on any failure)
  local extra=() log="$W/speak.$RANDOM.log"; [ -n "${2:-}" ] && extra=(-e "survey_greeting_choice=$2")
  (cd "$W/$1" && SPEAK_LOG="$log" ANSIBLE_COLLECTIONS_PATH="$MOCK" \
    ansible-playbook -i localhost, -c local playbooks/notify_greeting.yml "${extra[@]}" >"$log.out" 2>&1) \
    || { echo "playbook failed in $1 ($2):" >&2; tail -5 "$log.out" >&2; return 0; }
  [ -s "$log" ] && python3 -c "import json,sys;l=[json.loads(x) for x in open(sys.argv[1])];assert len(l)==1;print(l[0]['voice']+'|'+l[0]['msg'])" "$log"
}
fail=0; n=0
for c in "" $keys no_such_theme; do
  o="$(run old "$c")"; m="$(run new "$c")"; n=$((n+1))
  label="${c:-<default>}"
  if [ -n "$o" ] && [ "$o" = "$m" ]; then echo "ok    $label  (${o%%|*})"; else echo "FAIL  $label old=[$o] new=[$m]"; fail=1; fi
done
snarky="$(run new snarky)"; [ -n "$snarky" ] && [ "$(run new no_such_theme)" = "$snarky" ] && echo "ok    unknown key falls back to snarky" || { echo "FAIL  fallback"; fail=1; }
echo "inputs compared: $n"; exit $fail

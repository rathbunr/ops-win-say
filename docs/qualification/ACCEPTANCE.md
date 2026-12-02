# Acceptance

This document owns the verification procedures and pass/fail criteria. Evidence records go in `qualification/evidence/`, which is created on first use: one file per run, named `YYYY-MM-DD-<test-or-milestone>.md` (UTC date), with the revision, context and sanitized output.

## 1. Local baseline (template-provided)

| Field | Value |
|---|---|
| Requirement | `docs/STANDARD.md` §7.1 baseline layers |
| Preconditions | Repository checkout. ansible-core, ansible-lint and yamllint on `PATH`, at versions listed in `reference/COMPATIBILITY.md`. No network access required. `tests/harness.env` names the project's local converge scenario and negative tests; the harness fails if it is missing. |
| Execution context | Local shell. Run once per supported ansible-core, or inside the approved EE through `ansible-navigator exec -- tests/run-local.sh` if the EE contains ansible-lint and yamllint (check with `ansible-navigator images`). |
| Procedure | `tests/run-local.sh` |
| Expected result | Every line `PASS` or a justified `SKIP`; final line `RESULT: all checks passed (N skipped)`; exit code 0. A `SKIP` appears only when `tests/harness.env` deliberately disables a project scenario; state the reason in the PR. |
| Evidence | Full console output with revision and tool versions (printed by the harness) |
| Cleanup | Automatic. The harness writes only under a temporary directory it removes. |
| Known limitations | Converge and idempotency run only against local-connection hosts from `tests/harness.env`. This is not runtime qualification of managed hosts or AAP. |

| Check | Pass criterion |
|---|---|
| yamllint | `--strict` reports nothing |
| ansible-lint | Production profile, zero violations |
| security scan | No prohibited setting (a subset of `SECURITY.md` §2; see the script header) in non-Markdown files; `ansible-navigator.yml` sets `ANSIBLE_HOST_KEY_CHECKING: "True"`; no file at an AAP auto-install requirements path. Exception markers must name an existing `Accepted (security exception)` ADR outside `roles/`. |
| security scan self-test | Every case in `tests/security_scan_selftest.sh` gives its expected result |
| syntax-check | Every playbook under `playbooks/` parses; no playbooks is a failure |
| layout regression | Root `group_vars/` is ignored, inventory-relative variables load, `roles_path` resolves from any working directory, and no `ansible.cfg` means the run fails closed |
| docs index and links | Every relative link (inline, titled, reference-style, autolink) resolves; every Markdown file is indexed |
| role contract | For every entry point, `argument_specs` defaults equal `defaults/main.yml`; required inputs have no default |
| negative input | Every playbook in `NEGATIVE_TESTS` passes. The template's test proves a missing or world-writable `example_file_mode` is rejected by role argument validation (`argument_errors` names the input) before any task runs, and nothing is created. Empty list: `SKIP`. |
| converge guard | `CONVERGE_INVENTORY` and `CONVERGE_PLAYBOOK` exist, and every inventory host has `ansible_connection: local`. Otherwise the converge steps do not run. |
| check mode | `--check` run succeeds and at least one host ran |
| converge, then idempotency | Converge runs at least one host with `failed=0` and `unreachable=0`; the second run reports `changed=0` on every host. Empty `CONVERGE_PLAYBOOK`: all three steps `SKIP`. |

## 2. Project acceptance tests

Copy this block for each requirement in `PROJECT-CONTRACT.md` §4.

```markdown
### AT-NN — <title>

| Field | Value |
|---|---|
| Requirement | FR-/SR-/NFR-/OR-NN |
| Preconditions | |
| Execution context | <CLI via EE digest / AAP job template / host> |
| Input | |
| Procedure | <exact commands; mark read-only / mutating / destructive> |
| Expected result | <observable outcome, not only a return code> |
| Pass/fail criteria | |
| Evidence | <file in qualification/evidence/> |
| Cleanup | |
| Known limitations | |
```

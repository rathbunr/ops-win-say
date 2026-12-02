# Acceptance

This document owns the verification procedures and pass/fail criteria. Evidence records go in `qualification/evidence/`, which is created on first use: one file per run, named `YYYY-MM-DD-<test-or-milestone>.md` (UTC date), with the revision, context and sanitized output.

## 1. Local baseline (template-provided)

| Field | Value |
|---|---|
| Requirement | `docs/STANDARD.md` §7.1 baseline layers |
| Preconditions | Repository checkout. ansible-core, ansible-lint and yamllint on `PATH`, at versions listed in `reference/COMPATIBILITY.md`. No network access required. `tests/harness.env` names the project's local converge scenario, negative tests and project tests; the harness fails if it is missing. |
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
| project tests | Every playbook in `PROJECT_TESTS` passes: project-specific contract or consistency checks that run on `localhost` and change nothing outside `TEST_TMPDIR`. Empty list: `SKIP`. |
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

### AT-01 — Greeting is spoken on a Windows target (runtime)

| Field | Value |
|---|---|
| Requirement | FR-01, OR-01 |
| Preconditions | AAP job template with the survey attached (OPERATIONS.md §3.2), approved EE, one Windows target with audio |
| Execution context | AAP 2.7 job template |
| Input | Survey answer `pirate` |
| Procedure | Launch the job (**mutating**: produces sound only) |
| Expected result | The pirate greeting is heard on the target; the "Speak greeting message" result shows `voice: Microsoft David Desktop` |
| Pass/fail criteria | Pass if heard and the voice matches; fail otherwise |
| Evidence | `qualification/evidence/<date>-at-01.md`: job ID, `scm_revision`, sanitized task result |
| Cleanup | None |
| Known limitations | Not yet run (BL-02) |

### AT-02 — Behavior preserved by the retrofit (local)

| Field | Value |
|---|---|
| Requirement | FR-01 |
| Preconditions | Development venv; no target needed |
| Execution context | Local shell |
| Input | Every original theme key, the default, and an unknown key |
| Procedure | Render the selected voice and message with the pre-retrofit playbook (`ebf4ee2`) and with the role; compare (retrofit evidence §2) |
| Expected result | Identical voice and message for every input; unknown key renders `snarky` |
| Pass/fail criteria | Any difference fails |
| Evidence | [Retrofit evidence](evidence/2026-12-02-retrofit.md) |
| Cleanup | Temporary directory removed |
| Known limitations | Proves selection, not speech |

### AT-03 — Survey matches the greeting library (local)

| Field | Value |
|---|---|
| Requirement | FR-02, NFR-01 |
| Preconditions | Repository checkout |
| Execution context | `tests/run-local.sh` (project tests) |
| Input | `aap/notify_greeting.survey_spec.json`, `roles/win_say_greeting/defaults/main.yml` |
| Procedure | `ansible-playbook tests/survey_contract_check.yml` (read-only) |
| Expected result | Choices equal library keys in order; defaults match; every theme has a voice and a message |
| Pass/fail criteria | Assertion failure fails |
| Evidence | Harness output |
| Cleanup | None |
| Known limitations | Survey schema checked against upstream AWX source, not AAP 2.7 (BL-02) |

### AT-04 — No secrets or environment identities (local)

| Field | Value |
|---|---|
| Requirement | SR-01 |
| Preconditions | Repository checkout |
| Execution context | `tests/run-local.sh` (security scan) plus review |
| Input | Whole tree |
| Procedure | Run the harness; review new files for hostnames, accounts and credentials |
| Expected result | Scan passes; only `example.com` placeholders and the illustrative account name already in the README |
| Pass/fail criteria | Any secret or real identifier fails |
| Evidence | [Retrofit evidence](evidence/2026-12-02-retrofit.md) |
| Cleanup | None |
| Known limitations | The scan is a pattern subset (`SECURITY.md` §2) |

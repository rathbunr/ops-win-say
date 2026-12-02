# Inputs

This document owns variables, parameters, constraints and precedence. Executable sources are authoritative: types, choices and required status come from each role's `meta/argument_specs.yml`, and defaults come from `defaults/main.yml`. This page adds the ownership, scope and security context those files do not carry. `tests/role_contract_check.yml` keeps `argument_specs` defaults and `defaults/main.yml` in agreement.

## 1. Precedence used in this project

| Source | Use for | Notes |
|---|---|---|
| `roles/<role>/defaults/main.yml` | Safe, non-environment defaults | Lowest precedence. No security inputs. |
| `inventory/<env>/group_vars/` | Environment and group values | The authoritative location for environment values |
| `inventory/<env>/host_vars/` | Host-specific values | Overrides `group_vars` |
| AAP survey or launch input / `-e` | Explicitly authorized runtime choices only | Highest precedence. Do not use to mask configuration defects. |

Playbook `vars:`, `vars_files`, root-level `group_vars/` and `set_fact` overrides of inputs are not used (`docs/STANDARD.md` §4.2, §5.3).

## 2. Role `example`

Source: [`roles/example/meta/argument_specs.yml`](../../roles/example/meta/argument_specs.yml)

| Variable | Required | Scope / set in | Owner | Security classification | Failure behavior |
|---|---|---|---|---|---|
| `example_target_dir` | Yes | Environment: `inventory/<env>/group_vars/` | Project owner | Non-sensitive | Validation fails before any task runs |
| `example_file_mode` | Yes, no default | Environment: `inventory/<env>/group_vars/` | Project owner | Security input: controls file permissions; world-writable values are rejected | Validation fails before any task runs |
| `example_message` | No | Role default; override per environment | Project owner | Non-sensitive | — |

Replace this section with the project's real roles. Add one table per role.

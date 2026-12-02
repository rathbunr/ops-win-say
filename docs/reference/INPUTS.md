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

## 2. Role `win_say_greeting`

Source: [`roles/win_say_greeting/meta/argument_specs.yml`](../../roles/win_say_greeting/meta/argument_specs.yml). Defaults and theme text: [`roles/win_say_greeting/defaults/main.yml`](../../roles/win_say_greeting/defaults/main.yml).

| Variable | Required | Scope / set in | Owner | Security classification | Failure behavior |
|---|---|---|---|---|---|
| `survey_greeting_choice` | No (default `space2001`) | AAP survey ([`aap/notify_greeting.survey_spec.json`](../../aap/notify_greeting.survey_spec.json)) or `-e` at launch | Project owner | Non-sensitive | Unknown key: speaks `snarky` (by design, FR-01) |
| `greetings_library` | No (role default) | Role default; override only deliberately | Project owner | Non-sensitive | Must contain `snarky`; the survey contract test enforces it with the survey |

Both names predate the standard's `<role>_` prefix rule and are kept because AAP job templates and the survey use them (BL-05). The internal fact `win_say_greeting_active` is not an input.

### 2.1 Themes

| Key | Voice | Theme |
|---|---|---|
| `space2001` | Microsoft David Desktop | HAL-style countdown and liftoff (default) |
| `matrix` | Microsoft Mark Desktop | Red pill / blue pill hypervisor |
| `skynet` | Microsoft Zira Desktop | Skynet init... just kidding |
| `tactical` | Microsoft David Desktop | Military operations cadence |
| `fortress` | Microsoft David Desktop | Zero-trust security posture |
| `picard` | Microsoft Mark Desktop | Make it so, warp speed deployment |
| `grogu` | Microsoft Zira Desktop | Awkward silence... then compliance |
| `snarky` | Microsoft Zira Desktop | Meta-commentary on automation (fallback) |
| `coffee` | Microsoft Mark Desktop | Brewing the lab and the coffee in parallel |
| `forecast` | Microsoft Zira Desktop | Weather report: scattered containers, chance of YAML |
| `pirate` | Microsoft David Desktop | Failed handlers walk the plank |
| `play_by_play` | Microsoft Mark Desktop | Sportscaster calls the converge |
| `nature_documentary` | Microsoft David Desktop | The shy, nocturnal systems engineer |
| `zen` | Microsoft Zira Desktop | Your indentation is at peace |
| `dad_joke` | Microsoft David Desktop | Too many unresolved handlers |
| `captain` | Microsoft Mark Desktop | Tray tables up, secrets vaulted |
| `help_desk` | Microsoft Zira Desktop | Please hold while we turn it off and on again |

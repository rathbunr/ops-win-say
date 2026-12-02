# Design

This document owns the architecture, interfaces, trust boundaries and execution model. Decisions are recorded as ADRs in [`decisions/`](decisions/).

## 1. Context

The job speaks a message on each target Windows host. It changes no configuration, files or services on the target.

```mermaid
flowchart LR
  operator[Lab user] -->|survey: survey_greeting_choice| aap[AAP job template]
  operator -->|ansible-navigator -e| ee[Approved EE]
  aap --> ee
  ee -->|WinRM| hosts[Windows hosts: SAPI5 speech]
```

## 2. Components and interfaces

| Component | Interface (protocol, API, file) | Owner | Replaceable by |
|---|---|---|---|
| `playbooks/notify_greeting.yml` | Playbook path referenced by AAP job templates | Repository owner | Any playbook that includes the role |
| Role `win_say_greeting` | Inputs `survey_greeting_choice`, `greetings_library` (`INPUTS.md`) | Repository owner | — |
| `aap/notify_greeting.survey_spec.json` | AAP survey spec JSON (`/job_templates/<id>/survey_spec/`) | Repository owner | Survey defined in the AAP UI |
| `community.windows.win_say` | Ansible module | Ansible community (tier 4, ADR-0002) | `ansible.windows.win_powershell` with System.Speech (tier 1 module, custom script) |

## 3. Execution model

Record where each piece of automation runs and as whom (`docs/STANDARD.md` §5.5).

| Playbook / role | Runs on | Connection identity | `become` scope | Delegation / `run_once` |
|---|---|---|---|---|
| `playbooks/notify_greeting.yml` → `win_say_greeting` | Every host in the job's inventory (`hosts: all`, see BL-03) | WinRM machine credential from AAP, or the operator's inventory connection vars | None (`become: false`) | None |

## 4. Trust boundaries and credentials

| Boundary | Crossing mechanism | Credential (reference only) | Validation |
|---|---|---|---|
| EE → Windows host | WinRM (HTTPS, port 5986 recommended) | AAP machine credential; no credential in this repository | WinRM certificate validation stays enabled (`SECURITY.md` §2) |

## 5. Non-idempotent workflows

The greeting is a notification, not desired state: every run speaks again. `win_say` reports `ok`, never `changed` (**Source-derived**, community.windows 3.3.0 `win_say.ps1`), so a second run shows `changed=0` while it still speaks. Duplicate runs only repeat the sound. No evidence, recovery or retention applies.

## 6. Concurrency and shared resources

None. Concurrent runs on one host may overlap speech; this is harmless.

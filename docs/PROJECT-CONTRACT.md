# Project Contract

This contract is the controlling authority for scope, approved decisions, priorities and completion criteria. Changes need owner approval (`CONTRIBUTING.md` §1) and are recorded in §12.

| Field | Value |
|---|---|
| Project | `ops-win-say` |
| Owner / approver | Repository owner (`rathbunr`) |
| Standard version | Untagged template revision `7dbeb2a` (retrofit; re-baseline at `v1.0.0`, see ADR-0001) |
| Contract status | Draft |
| Last approved revision | None yet |

## 1. Business objective

Give lab users an audible, entertaining confirmation that their self-service lab deployment has started, selectable at launch, so a deployment is noticed without anyone watching a console.

## 2. Intended operational outcome

An AAP job template with a survey speaks the chosen greeting on the target Windows hosts. Measured by AT-01 (the greeting is heard and the job reports the voice used) and by the survey contract test.

## 3. Stakeholders

| Role | Name / team | Responsibility |
|---|---|---|
| Owner | Repository owner | Approves scope, decisions, milestone closure |
| Operators | Lab users of the AAP Self-Service Portal | Launch the job template and pick a theme |

## 4. Requirements

| ID | Type | Requirement | Acceptance test |
|---|---|---|---|
| FR-01 | Functional | Speak the theme selected by `survey_greeting_choice` with that theme's voice; an unknown key speaks `snarky` | AT-01, AT-02 |
| FR-02 | Functional | The AAP survey offers exactly the themes in the role's library, with the role default preselected | AT-03 |
| SR-01 | Security | No credentials, hostnames or environment identities in the repository; WinRM connection settings and credentials come from AAP or the operator's inventory | AT-04 |
| NFR-01 | Nonfunctional | Adding a theme needs one library entry plus its survey choice, guarded by the contract test | AT-03 |
| OR-01 | Operational | The job runs unprivileged (`become: false`) and gathers no facts | AT-01 |

Acceptance tests are defined in [`qualification/ACCEPTANCE.md`](qualification/ACCEPTANCE.md).

## 5. Scope

**In scope:** the `win_say_greeting` role, `playbooks/notify_greeting.yml`, the AAP survey spec, and their documentation and tests.

**Explicit exclusions:** creating or changing AAP inventories, credentials, execution environments or job templates other than attaching the survey; installing voices or audio devices on targets; WinRM configuration.

## 6. Dependencies and architectural boundaries

Depends on AAP (job template, inventory, WinRM machine credential), an approved EE containing `community.windows`, and Windows targets with SAPI5 voices and an audio device. The project changes nothing on targets except producing sound. Details: [`architecture/DESIGN.md`](architecture/DESIGN.md).

## 7. Assumptions and constraints

| ID | Assumption or constraint | Impact if wrong |
|---|---|---|
| A-01 | The approved EE contains `community.windows` with `win_say` (developed against 3.3.0) | The job fails with module not found |
| A-02 | The en-US voices David, Zira and Mark exist on targets | `win_say` falls back to the system default voice (**Source-derived**, 3.3.0) |
| A-03 | Existing AAP job templates reference `playbooks/notify_greeting.yml` and pass `survey_greeting_choice` | Renaming either breaks them; both are kept |

## 8. Approved technology choices

Record each choice as an ADR in [`architecture/decisions/`](architecture/decisions/), and list versions in [`reference/COMPATIBILITY.md`](reference/COMPATIBILITY.md).

| Choice | ADR |
|---|---|
| Adopt the enterprise engineering standard (retrofit) | ADR-0001 |
| Keep `community.windows.win_say` (tier 4) | ADR-0002 (Proposed) |

## 9. Applicable compliance frameworks

None. Lab notification only; no security control is implemented.

## 10. Risks

Risks are tracked in [`BACKLOG.md`](BACKLOG.md) with type `Security risk` or `Risk`.

## 11. Definition of done

The project is done when:
- every requirement in §4 has passed its acceptance test, with evidence recorded
- known defects and limitations are recorded in `BACKLOG.md`
- documentation is complete per `docs/STANDARD.md` §3
- the owner approves closure in `MILESTONES.md`

## 12. Change and approval record

| Date | Change | Approved by | Reference |
|---|---|---|---|
| 2026-12-02 | Contract created by retrofit to the enterprise standard; AAP survey and new themes added | Owner authorized the change and merge in chat on 2026-12-01: "That repo is low risk, you have permissions to change and merge branches and submit PR's on my behalf" | PR (this change) |

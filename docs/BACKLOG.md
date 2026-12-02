# Backlog

This document owns deferred work, defects, risks and discoveries. **A backlog entry does not authorize implementation.** Authorization comes through `MILESTONES.md` or an approved PR.

| Type | Use for |
|---|---|
| Defect | Behavior that contradicts a requirement or the standard |
| Security risk | Exposure, weakened control or open exception |
| Risk | Other threat to scope, schedule or outcome |
| Technical debt | Known shortcut that raises maintenance cost |
| Deferred requirement | Agreed requirement scheduled later |
| Optional enhancement | Proposed improvement, not required |
| Qualification gap | Claim not yet verified for a version or context |
| Architectural improvement | Structural change proposal |
| Out-of-scope discovery | Found during work, outside the contract |

## Entries

| ID | Type | Item | Raised | Disposition |
|---|---|---|---|---|
| BL-01 | Qualification gap | Independent reproduction by a second engineer has not occurred | M00 | Open |
| BL-02 | Qualification gap | AT-01 not yet run: no AAP or Windows target was available to the retrofit. The survey JSON was checked against upstream AWX source only. | M00 | Open: owner |
| BL-03 | Risk | The play targets `hosts: all`, so every host in the job's inventory speaks. Proposal: target a `windows` group or a `limit`. Behavior change; needs approval. | M00 | Proposed |
| BL-04 | Deferred requirement | README states MIT, but there is no `LICENSE` file, and the repository is public. Add the file or change the statement. | M00 | Owner decision |
| BL-05 | Technical debt | `survey_greeting_choice` and `greetings_library` lack the role prefix (`noqa` with reason). Renaming needs a compatibility window for existing job templates. | M00 | Accepted for now |
| BL-06 | Technical debt | `docs/aap-powershell-pattern.md` is generic AAP guidance that overlaps the standard (`STANDARD.md` §6.3) and holds AI-agent instructions that belong in `AGENTS.md`. Kept intact; consolidate in a shared location. | M00 | Proposed |
| BL-07 | Qualification gap | `community.windows` version in the approved EE is unknown; development used 3.3.0 | M00 | Open: owner (`COMPATIBILITY.md`) |
| BL-08 | Qualification gap | EE digest in `ansible-navigator.yml` is still the template placeholder | M00 | Open: owner |

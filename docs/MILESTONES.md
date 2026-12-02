# Milestones

This document owns current status, the milestone register and owner acceptance. Percent-complete figures and estimates are not used. Status changes only on evidence.

**Next authorized action:** owner reviews `PROJECT-CONTRACT.md` and ADR-0002, attaches the survey (`docs/operations/OPERATIONS.md` §3) and runs AT-01.

## Register

| ID | Objective | Depends on | Exit criteria | Status | Revision | Evidence | Blockers / open decisions | Owner acceptance |
|---|---|---|---|---|---|---|---|---|
| M00 | Retrofit to the enterprise standard; AAP survey and new themes | — | Local harness passes; behavior preserved (AT-02); `PROJECT-CONTRACT.md` approved | Complete — pending acceptance | Retrofit PR | [Retrofit evidence](qualification/evidence/2026-12-02-retrofit.md) | ADR-0002 (tier-4 approval); AT-01 runtime run | Pending |

Status values: `Not started`, `Authorized`, `In progress`, `Blocked`, `Complete — pending acceptance`, `Accepted`.

## Milestone records

Add one section per milestone when work starts:

```markdown
### Mxx — <title>

- Authorized: <date, by, scope>
- Planned checkpoints: <list>
- Implementation revisions: <SHAs / PRs>
- Evidence: <links into qualification/evidence/>
- Outcome: <what was demonstrated, with evidence labels>
- Acceptance: <date, by> or "pending"
```

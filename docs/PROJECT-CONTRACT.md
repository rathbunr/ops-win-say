# Project Contract

This contract is the controlling authority for scope, approved decisions, priorities and completion criteria. Changes need owner approval (`CONTRIBUTING.md` §1) and are recorded in §12.

| Field | Value |
|---|---|
| Project | TODO(init): repository name |
| Owner / approver | TODO(init): name or role |
| Standard version | TODO(init): template tag adopted, for example `v1.0.0` (see ADR-0001) |
| Contract status | Draft |
| Last approved revision | TODO(init): commit SHA once approved |

## 1. Business objective

TODO(init): the business outcome this project delivers, independent of technology.

## 2. Intended operational outcome

TODO(init): what operates differently once the project is done, and how it is measured.

## 3. Stakeholders

| Role | Name / team | Responsibility |
|---|---|---|
| Owner | TODO(init) | Approves scope, decisions, milestone closure |
| Operators | TODO(init) | Run the delivered capability |

## 4. Requirements

| ID | Type | Requirement | Acceptance test |
|---|---|---|---|
| FR-01 | Functional | TODO(init) | AT-01 |
| SR-01 | Security | TODO(init) | AT-… |
| NFR-01 | Nonfunctional | TODO(init) | AT-… |
| OR-01 | Operational | TODO(init) | AT-… |

Acceptance tests are defined in [`qualification/ACCEPTANCE.md`](qualification/ACCEPTANCE.md).

## 5. Scope

**In scope:** TODO(init)

**Explicit exclusions:** TODO(init)

## 6. Dependencies and architectural boundaries

TODO(init): systems, services and teams this project depends on, and the boundary it must not cross. Details go in [`architecture/DESIGN.md`](architecture/DESIGN.md).

## 7. Assumptions and constraints

| ID | Assumption or constraint | Impact if wrong |
|---|---|---|
| A-01 | TODO(init) | |

## 8. Approved technology choices

Record each choice as an ADR in [`architecture/decisions/`](architecture/decisions/), and list versions in [`reference/COMPATIBILITY.md`](reference/COMPATIBILITY.md).

| Choice | ADR |
|---|---|
| Adopt the enterprise engineering standard | ADR-0001 |

## 9. Applicable compliance frameworks

TODO(init): which frameworks from `SECURITY.md` §6 apply, the control ownership and the evidence location. Write "None" if none apply.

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
| TODO(init) | Contract created from template | | |

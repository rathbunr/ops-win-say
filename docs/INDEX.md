# Documentation Index

Every active document is listed here with its single area of authority. Check this index before creating a document (`STANDARD.md` §3.2). `tests/docs_index_check.yml` fails if a Markdown file is missing from this index or a relative link is broken.

## Governance and standards

| Document | Authoritative for |
|---|---|
| [README](../README.md) | Project overview and navigation |
| [AGENTS](../AGENTS.md) | AI agent execution rules and session-start read order |
| [CONTRIBUTING](../CONTRIBUTING.md) | Approval, branches, commits, PRs, releases, rollback |
| [SECURITY](../SECURITY.md) | Security engineering requirements, exceptions, vulnerability handling |
| [STANDARD](STANDARD.md) | Engineering standard: documentation, layout, Ansible, AAP, testing, template lifecycle |
| [INITIATION](INITIATION.md) | New-project checklist and AI initialization prompt |
| [PROJECT-CONTRACT](PROJECT-CONTRACT.md) | Business objective, requirements, scope, approved choices, definition of done |
| [MILESTONES](MILESTONES.md) | Status, milestone register, next authorized action, owner acceptance |
| [BACKLOG](BACKLOG.md) | Defects, risks, deferred work, qualification gaps |

## Architecture (explanation)

| Document | Authoritative for |
|---|---|
| [DESIGN](architecture/DESIGN.md) | Architecture, interfaces, execution model, trust boundaries |
| [ADR-0000 template](architecture/decisions/0000-template.md) | ADR format |
| [ADR-0001](architecture/decisions/0001-adopt-enterprise-standard.md) | Adopted standard version (retrofit) |
| [ADR-0002](architecture/decisions/0002-keep-community-windows-win-say.md) | Speech module choice |

## Operations (how-to)

| Document | Authoritative for |
|---|---|
| [OPERATIONS](operations/OPERATIONS.md) | Prerequisites, install, configure, run (CLI and AAP) |
| [RECOVERY](operations/RECOVERY.md) | Diagnostics, known failure modes, restoration |
| [AAP PowerShell pattern](aap-powershell-pattern.md) | Pre-existing general AAP REST reference (BL-06) |

## Reference

| Document | Authoritative for |
|---|---|
| [INPUTS](reference/INPUTS.md) | Variable ownership, scope, security classification, precedence |
| [COMPATIBILITY](reference/COMPATIBILITY.md) | Supported and tested versions per execution context; collections and tiers |

## Qualification

| Document | Authoritative for |
|---|---|
| [ACCEPTANCE](qualification/ACCEPTANCE.md) | Verification procedures, pass/fail criteria, evidence format |
| [Retrofit evidence](qualification/evidence/2026-12-02-retrofit.md) | Retrofit validation, behavior equivalence |

## Repository templates

| Document | Authoritative for |
|---|---|
| [Pull request template](../.github/pull_request_template.md) | PR content requirements |

# ADR-0001: Adopt the enterprise engineering standard

| Field | Value |
|---|---|
| Status | Proposed (owner acceptance pending) |
| Date | 2026-12-02 |
| Deciders | Repository owner |
| Related | `docs/STANDARD.md`, `docs/PROJECT-CONTRACT.md` |

## Context

This repository was generated from `enterprise-project-template`. GitHub template generation copies files once, with unrelated history, so later template releases are not applied automatically (`docs/STANDARD.md` §9).

## Decision

Adopt the enterprise engineering standard by **retrofit** (template `docs/INITIATION.md` §3, proposed in the template at the time). The template had no release tag, so the import pins template commit **`7dbeb2a`** (merged `main` of `rathbunr/enterprise-project-template`). Re-baseline to `v1.0.0` when it is tagged, using `docs/STANDARD.md` §9.

| Item | Value |
|---|---|
| Verbatim import commit (R2) | `bc07fa5` in this repository: 43 template files, byte-identical, `.template/` excluded |
| Collisions (R1) | `README.md`: kept, and extended with standard navigation |
| Removed template example content | `inventory/example/`, `roles/example/`, `playbooks/site.yml`, `tests/negative_missing_input.yml` |
| Pre-existing content | `playbooks/notify_greeting.yml` kept at its path (AAP job templates reference it); its vars and tasks moved verbatim into role `win_say_greeting`. `docs/aap-powershell-pattern.md` kept unchanged (BL-06). |

Project-specific extensions or deviations:
- `tests/run-local.sh`, `tests/harness.env`, `tests/layout_probe.sh` and `docs/qualification/ACCEPTANCE.md` §1 carry two harness changes also proposed to the template (`PROJECT_TESTS`, probe environment isolation). Expect identical-change merges when adopting the tagged template.
- Legacy variable names keep `noqa` exceptions (BL-05).
- [ADR-0002](0002-keep-community-windows-win-say.md): `community.windows` (tier 4).

## Consequences

- `docs/STANDARD.md`, `AGENTS.md`, `SECURITY.md` and `CONTRIBUTING.md` govern this project at the recorded version.
- Adopting a later template version follows `STANDARD.md` §9 and is recorded in a new ADR.

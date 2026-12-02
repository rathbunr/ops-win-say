# Compatibility

This document owns supported and tested versions per execution context. Evidence from one row does not qualify another (`docs/STANDARD.md` §2.2).

## 1. Execution contexts

| Context | Component | Version / digest | Support basis | Qualification state | Evidence |
|---|---|---|---|---|---|
| CLI | ansible-navigator | TODO(init) | | | |
| CLI and AAP | Execution environment | TODO(init): `registry.example.com/<ee>@sha256:<digest>` | | | |
| EE | ansible-core | TODO(init): read from the EE | | | |
| AAP | Platform | TODO(init) | | | |
| Managed host | OS / Python | TODO(init) | | | |
| Development only | Local venv ansible-core | TODO(init) | Not qualifying for AAP | | |

## 2. Collections

| Collection | Version | Tier (`STANDARD.md` §5.1) | Source | Supplied by | Approval |
|---|---|---|---|---|---|
| ansible.builtin | ships with ansible-core | 5 | ansible-core | EE | n/a |

## 3. Template baseline

The template's own validation evidence (layout discovery, syntax, idempotency) covers upstream ansible-core 2.16, 2.18 and 2.20 in a local virtual environment. A project inherits no qualification from it. Re-run `tests/run-local.sh` in your own contexts.

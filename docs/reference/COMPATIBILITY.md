# Compatibility

This document owns supported and tested versions per execution context. Evidence from one row does not qualify another (`docs/STANDARD.md` §2.2).

## 1. Execution contexts

| Context | Component | Version / digest | Support basis | Qualification state | Evidence |
|---|---|---|---|---|---|
| CLI | ansible-navigator | Not yet selected | | Proposed | |
| CLI and AAP | Execution environment | Not yet recorded: approved EE containing `community.windows` (BL-08) | | Proposed | |
| EE | ansible-core | Read from the EE when recorded | | Proposed | |
| AAP | Platform | AAP 2.7 (owner's lab) | Red Hat | Proposed (AT-01 not run) | |
| Managed host | OS / Python | Windows Server 2025 with en-US voices; PowerShell over WinRM (no Python) | Microsoft | Proposed (AT-01 not run) | |
| Development only | Local venv ansible-core | 2.16.20, 2.18.20, 2.20.11 (PyPI); ansible-lint 26.11.1; yamllint 1.38.0 | Not qualifying for AAP | Syntax-validated | [Retrofit evidence](../qualification/evidence/2026-12-02-retrofit.md) |

## 2. Collections

| Collection | Version | Tier (`STANDARD.md` §5.1) | Source | Supplied by | Approval |
|---|---|---|---|---|---|
| ansible.builtin | ships with ansible-core | 5 | ansible-core | EE | n/a |
| community.windows | 3.3.0 for development; EE version unrecorded (BL-07) | 4 | github.com/ansible-collections/community.windows | EE | ADR-0002 (Proposed) |
| ansible.windows | 3.9.2 for development (dependency of community.windows) | 1 if Red Hat certified in the EE (**Unverified** here) | github.com/ansible-collections/ansible.windows | EE | Confirm when the EE is recorded |

## 3. Template baseline

The template's own validation evidence (layout discovery, syntax, idempotency) covers upstream ansible-core 2.16, 2.18 and 2.20 in a local virtual environment. A project inherits no qualification from it. Re-run `tests/run-local.sh` in your own contexts.

# ADR-0002: Keep community.windows.win_say for speech

| Field | Value |
|---|---|
| Status | Proposed (tier-4 content needs owner approval, `STANDARD.md` §5.1) |
| Date | 2026-12-02 |
| Deciders | Repository owner |
| Related | FR-01, A-01, BL-07, `docs/reference/COMPATIBILITY.md` |

## Context

The project's only action is text-to-speech on Windows. `community.windows` is a community collection (tier 4). `win_say` is not deprecated in 3.3.0 (**Source-derived**: no `meta/runtime.yml` entry), supports check mode, and falls back to the default voice when a voice is missing.

## Options considered

| Option | Pros | Cons |
|---|---|---|
| A. Keep `community.windows.win_say` | Already in use; declarative module; documented parameters | Tier 4: community support only |
| B. `ansible.windows.win_powershell` with `System.Speech` | Module from a collection that may be certified (tier 1) | The speech logic becomes custom PowerShell (tier 6), which the standard ranks lower than a maintained module |

## Decision

Keep option A. Record the EE's `community.windows` version in `COMPATIBILITY.md` (BL-07).

## Consequences

The EE must contain `community.windows`. If the module is ever deprecated, option B is the documented fallback.

## Evidence and references

- `ansible-doc community.windows.win_say` (3.3.0)
- community.windows 3.3.0 `plugins/modules/win_say.ps1`, `meta/runtime.yml`

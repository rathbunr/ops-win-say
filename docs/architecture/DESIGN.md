# Design

This document owns the architecture, interfaces, trust boundaries and execution model. Decisions are recorded as ADRs in [`decisions/`](decisions/).

## 1. Context

TODO(init): a diagram or table of the systems this project touches and what it changes on each.

```mermaid
flowchart LR
  operator[Operator] -->|launch| aap[AAP job template]
  operator -->|ansible-navigator| ee[Approved EE]
  aap --> ee
  ee -->|SSH / WinRM| hosts[Managed hosts]
```

## 2. Components and interfaces

| Component | Interface (protocol, API, file) | Owner | Replaceable by |
|---|---|---|---|
| TODO(init) | | | |

## 3. Execution model

Record where each piece of automation runs and as whom (`docs/STANDARD.md` §5.5).

| Playbook / role | Runs on | Connection identity | `become` scope | Delegation / `run_once` |
|---|---|---|---|---|
| `playbooks/site.yml` → `example` | Inventory group `example` | Inventory connection vars | None | None |

## 4. Trust boundaries and credentials

| Boundary | Crossing mechanism | Credential (reference only) | Validation |
|---|---|---|---|
| TODO(init) | | | |

## 5. Non-idempotent workflows

TODO(init): write "None", or for each workflow give the reason, transaction boundary, submission identity, duplicate-execution risk, concurrency restriction, evidence, recovery and retention (`STANDARD.md` §5.4).

## 6. Concurrency and shared resources

TODO(init): shared resources and how runs are serialized across AAP templates and CLI (`STANDARD.md` §6.4).

# Operations

This document owns the installation, configuration and normal operating procedures. Troubleshooting and restoration are in [`RECOVERY.md`](RECOVERY.md). Inputs are defined in [`../reference/INPUTS.md`](../reference/INPUTS.md).

## 1. Prerequisites

| Item | Requirement | Verified by |
|---|---|---|
| Execution environment | Approved EE image, pinned by digest in `COMPATIBILITY.md` | `podman image inspect <image>@<digest>` |
| ansible-navigator | Version listed in `COMPATIBILITY.md` | `ansible-navigator --version` |
| Access | Credentials referenced in `DESIGN.md` §4, from the approved secret store | — |
| Inventory | `inventory/<env>/hosts.yml` for the target environment | `ansible-navigator inventory -i inventory/<env> --list -m stdout` |

## 2. Install

TODO(init): steps that establish a functioning service. Write "Not applicable" if the project only configures existing systems.

## 3. Configure

1. Set environment values in `inventory/<env>/group_vars/` and `host_vars/` (inputs: `INPUTS.md`).
2. Reference secrets through Vault or AAP credentials, never inline (`SECURITY.md` §3).

## 4. Run

### 4.1 CLI (approved EE)

**Mutating.** Run a check-mode preview first:

```bash
ansible-navigator run playbooks/site.yml -i inventory/<env> --check --diff
ansible-navigator run playbooks/site.yml -i inventory/<env>
```

### 4.2 AAP

| Object | Setting |
|---|---|
| Project | This repository. Pin the branch or tag. "Update revision on launch" per project policy. |
| Execution environment | Same image digest as the CLI |
| Inventory | Sourced from this project: `inventory/<env>/hosts.yml`. Its adjacent `group_vars/` and `host_vars/` are expected to be imported; verify in your AAP version (**Unverified** on 2.7). |
| Job template | Playbook `playbooks/site.yml`. Prompt-on-launch extra vars disabled unless a survey is defined. |

Launch by API (PowerShell; **mutating**). The token comes from the approved secret store. Confirm the API path against your platform's API schema before use (**Unverified** on 2.7):

```powershell
$headers = @{ Authorization = "Bearer $env:AAP_TOKEN" }   # set from the secret store; never echo it
$body    = @{ limit = 'example' } | ConvertTo-Json         # explicit JSON body
Invoke-RestMethod -Method Post -Headers $headers -ContentType 'application/json' `
  -Uri "https://aap.example.com/api/controller/v2/job_templates/<id>/launch/" -Body $body
```

Then read the job back. Confirm `status`, `scm_revision` (it must equal the intended commit) and the host summary.

## 5. Verify outcome

TODO(init): how an operator confirms the business outcome, not just job success. Link the acceptance tests.

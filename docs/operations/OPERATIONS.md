# Operations

This document owns the installation, configuration and normal operating procedures. Troubleshooting and restoration are in [`RECOVERY.md`](RECOVERY.md). Inputs are defined in [`../reference/INPUTS.md`](../reference/INPUTS.md).

## 1. Prerequisites

| Item | Requirement | Verified by |
|---|---|---|
| Execution environment | Approved EE image, pinned by digest in `COMPATIBILITY.md` | `podman image inspect <image>@<digest>` |
| ansible-navigator | Version listed in `COMPATIBILITY.md` | `ansible-navigator --version` |
| Access | Credentials referenced in `DESIGN.md` §4, from the approved secret store | — |
| Inventory | Supplied by AAP or by the operator (`-i <inventory>`). This repository ships none. Hosts need WinRM connection variables. | `ansible-navigator inventory -i <inventory> --list -m stdout` |
| Targets | Windows with SAPI5 voices, Windows Audio service running and an audio device | RECOVERY.md §2 |
| Development only | `community.windows` and `ansible.windows` for lint and syntax-check, from `requirements/dev-collections.yml`, installed outside the repository; then `export ANSIBLE_COLLECTIONS_PATH=<dir>` before `tests/run-local.sh` | `ansible-doc community.windows.win_say` |

## 2. Install

Not applicable. The project only speaks on existing hosts.

## 3. Configure

1. Connection settings and credentials come from the AAP inventory and machine credential, never from this repository (`SECURITY.md` §3).
2. **Attach the survey** (**mutating**, one job template). The JSON body is `aap/notify_greeting.survey_spec.json`. The route `/job_templates/<id>/survey_spec/` and the `survey_enabled` field are **Source-derived** from upstream AWX; the `/api/controller/v2/` prefix on AAP 2.7 is **Unverified**. Read the template first, then write, then read back:

   ```powershell
   $controllerApi = 'https://aap.example.com/api/controller/v2'   # confirm with GET $controllerApi/ping/
   $jt = '<job_template_id>'
   Invoke-RestMethod "$controllerApi/job_templates/$jt/" -Authentication Bearer -Token $aapToken |
     Select-Object id, name, playbook, survey_enabled                 # read-only
   $spec = Get-Content -Raw aap/notify_greeting.survey_spec.json
   Invoke-RestMethod -Method Post "$controllerApi/job_templates/$jt/survey_spec/" -Authentication Bearer `
     -Token $aapToken -ContentType 'application/json' -Body $spec
   Invoke-RestMethod -Method Patch "$controllerApi/job_templates/$jt/" -Authentication Bearer `
     -Token $aapToken -ContentType 'application/json' -Body '{"survey_enabled": true}'
   Invoke-RestMethod "$controllerApi/job_templates/$jt/survey_spec/" -Authentication Bearer -Token $aapToken  # read back
   ```

   `$aapToken` is a SecureString from `Read-Host -AsSecureString` or the approved secret store; never print it. Certificate validation stays on.
3. **Add a theme:** add an entry under `greetings_library` in `roles/win_say_greeting/defaults/main.yml`, add its key to `choices` in the survey JSON in the same position, run `tests/run-local.sh` (the survey contract test enforces the match), then re-attach the survey (step 2).

## 4. Run

### 4.1 CLI (approved EE)

**Mutating.** Run a check-mode preview first:

```bash
ansible-navigator run playbooks/notify_greeting.yml -i <inventory> --check     # selects the theme; check mode speaks nothing
ansible-navigator run playbooks/notify_greeting.yml -i <inventory> -e survey_greeting_choice=pirate
```

### 4.2 AAP

| Object | Setting |
|---|---|
| Project | This repository. Pin the branch or tag. "Update revision on launch" per project policy. |
| Execution environment | Same image digest as the CLI |
| Inventory | The lab's existing Windows inventory with WinRM variables. Use `limit` to choose hosts (BL-03). |
| Job template | Playbook `playbooks/notify_greeting.yml`; machine credential with WinRM access; survey from step 3.2; prompt-on-launch extra vars disabled. |

Launch by API (PowerShell; **mutating**). The token comes from the approved secret store. Confirm the API path against your platform's API schema before use (**Unverified** on 2.7):

```powershell
$headers = @{ Authorization = "Bearer $env:AAP_TOKEN" }   # set from the secret store; never echo it
$body    = @{ extra_vars = @{ survey_greeting_choice = 'dad_joke' } } | ConvertTo-Json -Depth 3   # survey answer
Invoke-RestMethod -Method Post -Headers $headers -ContentType 'application/json' `
  -Uri "https://aap.example.com/api/controller/v2/job_templates/<id>/launch/" -Body $body
```

Then read the job back. Confirm `status`, `scm_revision` (it must equal the intended commit) and the host summary.

## 5. Verify outcome

Someone near a target hears the chosen greeting, and the job output for "Speak greeting message" shows the `voice` actually used. A different voice means it is not installed on that host (RECOVERY.md §2). Acceptance: AT-01 in [`../qualification/ACCEPTANCE.md`](../qualification/ACCEPTANCE.md).

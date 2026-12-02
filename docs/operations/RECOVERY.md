# Recovery

This document owns troubleshooting and restoration. Follow the diagnostic discipline in `docs/STANDARD.md` §8: preserve evidence, run consolidated read-only diagnostics, and escalate after two unsuccessful attempts at the same failure.

## 1. Read-only diagnostics

```bash
git rev-parse HEAD                                        # exact revision in use
ansible-navigator --version
ansible-navigator config dump -m stdout --only-changed    # effective config and its origin
ansible-navigator inventory -i <inventory> --host <host> -m stdout   # resolved host variables
```

On AAP, confirm the job's `scm_revision`, its execution environment, and that the job output contains no "ignoring it as an ansible.cfg source" warning.

## 2. Known failure modes

| Symptom | Likely cause | Corrective action | Evidence label |
|---|---|---|---|
| `the role 'X' was not found` | `ansible.cfg` not loaded: wrong working directory, world-writable directory, or `ANSIBLE_CONFIG` override | Run from the repository root; check directory permissions; on AAP check the job output for the world-writable warning | Verified (CLI) |
| Variables undefined although set in a `group_vars/` file | `group_vars/` placed outside `inventory/<env>/` | Move it under `inventory/<env>/` (`STANDARD.md` §4.2) | Verified |
| `Host key verification failed` | Host-key checking is on, as required, and the target key is not in the `known_hosts` the run uses | Distribute the key from an approved source. Never disable checking (`SECURITY.md` §2). | Unverified (standard OpenSSH message; not exercised by the template) |
| `Validation of arguments failed` | A required role input is missing or invalid | Supply the input named in the message (see `INPUTS.md`) | Verified |
| Deprecation warning "Using a mapping for `action` is deprecated" on ansible-core 2.16 or 2.18 | ansible-core's own argument-validation task for any role with `meta/argument_specs.yml`; not project content. Not printed by 2.20. | None needed | Verified (2.16.20, 2.18.20, 2.20.11) |
| Job succeeds but nothing is heard | No audio device, Windows Audio service stopped, or volume muted on the target | Check the target's audio; `win_say` cannot produce sound without a device (module notes) | Documented (module docs) |
| Output shows a different `voice` than the theme's | Requested SAPI5 voice not installed; the module falls back to the default voice | Install the voice, or change the theme's voice; list installed voices with the PowerShell in `ansible-doc community.windows.win_say` | Source-derived (3.3.0) |
| `couldn't resolve module/action 'community.windows.win_say'` | The EE lacks `community.windows` | Use the approved EE that contains it (A-01, BL-07) | Unverified (standard Ansible message) |
| Survey attach returns HTTP 400 | Survey JSON invalid, or default not among choices | Run `tests/run-local.sh` (survey contract test), then re-post | Source-derived (AWX validation) |
| The `snarky` greeting plays instead of the chosen one | The theme key is not in `greetings_library` | Use a key from the survey; fallback is by design (FR-01) | Verified (retrofit evidence) |

## 3. Restore

Nothing on targets needs restoring. To roll back the repository, point the AAP project at the previous known-good commit, or revert the PR. To remove the survey: `DELETE <controller-api>/job_templates/<id>/survey_spec/` (**destructive**) and set `survey_enabled` to false.

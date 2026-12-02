# Recovery

This document owns troubleshooting and restoration. Follow the diagnostic discipline in `docs/STANDARD.md` §8: preserve evidence, run consolidated read-only diagnostics, and escalate after two unsuccessful attempts at the same failure.

## 1. Read-only diagnostics

```bash
git rev-parse HEAD                                        # exact revision in use
ansible-navigator --version
ansible-navigator config dump -m stdout --only-changed    # effective config and its origin
ansible-navigator inventory -i inventory/<env> --host <host> -m stdout   # resolved host variables
```

On AAP, confirm the job's `scm_revision`, its execution environment, and that the job output contains no "ignoring it as an ansible.cfg source" warning.

## 2. Known failure modes

| Symptom | Likely cause | Corrective action | Evidence label |
|---|---|---|---|
| `the role 'X' was not found` | `ansible.cfg` not loaded: wrong working directory, world-writable directory, or `ANSIBLE_CONFIG` override | Run from the repository root; check directory permissions; on AAP check the job output for the world-writable warning | Verified (CLI) |
| Variables undefined although set in a `group_vars/` file | `group_vars/` placed outside `inventory/<env>/` | Move it under `inventory/<env>/` (`STANDARD.md` §4.2) | Verified |
| `Host key verification failed` | Host-key checking is on, as required, and the target key is not in the `known_hosts` the run uses | Distribute the key from an approved source. Never disable checking (`SECURITY.md` §2). | Unverified (standard OpenSSH message; not exercised by the template) |
| `Validation of arguments failed` | A required role input is missing or invalid | Supply the input named in the message (see `INPUTS.md`) | Verified |
| TODO(init): project-specific | | | |

## 3. Restore

TODO(init): how to return the managed system to a known-good state, and how to roll the repository back to the last known-good tag (`CONTRIBUTING.md` §6).

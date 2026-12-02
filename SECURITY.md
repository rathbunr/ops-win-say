# Security

This document owns the security engineering requirements and vulnerability handling for this repository. Security takes precedence over every other requirement (see `docs/STANDARD.md` §1).

## 1. Reporting a vulnerability

Report a suspected vulnerability or exposed secret privately to the repository owner listed in `docs/PROJECT-CONTRACT.md`. Do not open a public issue and do not include the secret value in the report. Describe where it is (file, revision, log) so it can be rotated and removed.

**Exposed secret response:**
1. Revoke or rotate the credential at its source first.
2. Remove it from the working tree.
3. Decide with the owner whether history rewriting is required. Rotation is mandatory either way, because a rewritten history does not un-expose a pushed secret.
4. Record the incident and its disposition in `docs/BACKLOG.md` as a security risk entry, with no secret value.

## 2. Mandatory controls

Automation must preserve:
- TLS certificate validation and enterprise CA trust
- FIPS mode and approved cryptographic policies
- SELinux enforcing
- fapolicyd enforcement
- auditing
- least privilege and approved authentication methods
- integrity verification and controlled software provenance

The following are **prohibited** without an approved exception (§5):

| Prohibited | Use instead |
|---|---|
| `validate_certs: false`, `--insecure`, `-k`, `--tls-verify=false`, `verify=False` | Install the enterprise CA in the trust store, or pass the CA bundle path |
| `StrictHostKeyChecking=no`, `UserKnownHostsFile=/dev/null`, `host_key_checking = False` | Manage `known_hosts` from an approved source |
| `setenforce 0`, SELinux permissive or disabled | Correct contexts, booleans or a reviewed policy module |
| Stopping or disabling fapolicyd | A scoped trust or rule entry |
| `become` on a whole play when only some tasks need it | Task- or block-scoped `become` |
| Credentials, tokens, keys or passwords in the repository, including in examples | Vault, AAP credentials, secrets manager, placeholders |
| Unique machine identities, enrollment credentials or shared private keys in reusable roles or images | Inject at deployment or enrollment time |

**ansible-runner disables host-key checking by default.** ansible-runner, which ansible-navigator uses, sets `ANSIBLE_HOST_KEY_CHECKING=False` unless the variable is already set. Environment variables override `ansible.cfg` (**Verified**: ansible-navigator 26.11.1 with `--ee false`; **Source-derived**: `ansible_runner/config/_base.py`). The template therefore sets `ANSIBLE_HOST_KEY_CHECKING: "True"` in `ansible-navigator.yml`, and the security scan enforces it. Managed hosts' keys must then be distributed from an approved source (`known_hosts`). Upstream AWX also defaults to `ANSIBLE_HOST_KEY_CHECKING = False` (**Source-derived**, AWX devel `awx/settings/defaults.py`). Behavior on AAP 2.7 and the supported override (job setting *Extra Environment Variables*) are **Unverified**; see `docs/STANDARD.md` §6.4.

`tests/security_scan.sh` implements a **subset** of the table above as a pattern scan; its header lists what it does not cover. Change the table and the scan together. An approved exception line carries the marker `# security-exception: ADR-NNNN`. The scan accepts the marker only when that ADR exists with status `Accepted (security exception)` and the file is not under `roles/`.

## 3. Secrets handling

- Secrets come only from Ansible Vault, approved AAP credentials, an approved enterprise secrets manager or a secure token mechanism.
- Never ask anyone to paste a secret into a chat, an issue, a PR or an AI conversation. Use a placeholder such as `<from-vault:aap_api_token>` and name the secret reference.
- Vault password files and decrypted material never enter the repository. `.gitignore` entries are a backstop, not the control.
- Logs, job output and evidence files are sanitized before commit.
- Use `no_log: true` only on tasks that handle secret values. When a `no_log` task fails, a following task must report *which* condition failed (not the value), so the failure stays diagnosable. **An undiagnosable failure is a defect.**
- Files holding secrets on managed hosts get the narrowest workable owner, group and mode (for example `0600` or `0640`) and the correct SELinux context.

## 4. Identity and authentication

Prefer enterprise identity: Kerberos, PKI, IdM, Active Directory trust and smart-card/PIV where applicable. Keep manufacturing, deployment, enrollment and operational configuration separate, so reusable artifacts never carry the identity of one environment.

## 5. Security exceptions

An exception is allowed only with all of the following, recorded as an ADR with status `Accepted (security exception)`:
- business justification
- the specific control affected and its scope (hosts, tasks, duration)
- a risk assessment and compensating controls
- explicit owner approval
- a disposition: expiry date or remediation backlog item

Do not ship an exception in the template or in a reusable role.

## 6. Compliance frameworks

Evaluate applicability per project in `docs/PROJECT-CONTRACT.md`. Do not impose every framework on every repository.

| Framework | Typical applicability |
|---|---|
| NIST SP 800-218 (SSDF) | Software development practices for any project producing automation |
| NIST SP 800-53 / 800-128 | Control implementation and security-focused configuration management in regulated environments |
| DISA STIG / CIS Benchmarks | Projects that configure hardened platforms |
| FIPS 140-3 | Projects that run on or configure FIPS-mode systems |

Record which framework controls the project implements, who owns them, where the implementation boundary is and what evidence demonstrates them. The presence of tools, packages or settings is not compliance. Never claim certification.

## 7. Review checklist (pull requests)

- [ ] No secrets, tokens or keys, including in examples and test fixtures
- [ ] No environment-specific hostnames, addresses or identities in reusable content
- [ ] No prohibited setting from §2 (`tests/security_scan.sh` passes; it covers a subset, so review still applies)
- [ ] `no_log` used only where needed, with diagnosable failures
- [ ] Privilege escalation scoped to the tasks that need it
- [ ] New third-party content tiered and approved (`docs/STANDARD.md` §5.1)

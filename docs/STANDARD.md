# Enterprise Engineering Standard

| Field | Value |
|---|---|
| Standard version | `1.0.0` |
| Status | Released with template tag `v1.0.0`; an earlier `-rc` tag means pending owner acceptance |
| Owner | Owner of the `enterprise-project-template` repository |
| Applies to | Every repository generated from `enterprise-project-template` |

This document owns the engineering standard: documentation, repository layout, Ansible, AAP, testing, troubleshooting and template lifecycle. Other documents own their subjects and are referenced, not restated:

| Subject | Authoritative document |
|---|---|
| Security engineering and vulnerability handling | [`SECURITY.md`](../SECURITY.md) |
| Git workflow, commits, pull requests, releases | [`CONTRIBUTING.md`](../CONTRIBUTING.md) |
| AI agent execution rules | [`AGENTS.md`](../AGENTS.md) |
| Project scope and approved decisions | [`PROJECT-CONTRACT.md`](PROJECT-CONTRACT.md) |

A project may extend this standard in its own `PROJECT-CONTRACT.md` or ADRs. It may not weaken a security requirement without an approved exception (see `SECURITY.md`).

---

## 1. Precedence and principles

When requirements conflict, apply this order:

1. Security.
2. Previously approved decisions.
3. Technical correctness.
4. Supportability and maintainability.
5. Reproducibility.
6. Execution speed.

Apply KISS, DRY, least privilege, separation of responsibilities, declarative desired state, idempotency, fail closed, explicit inputs and outputs, native capabilities first and secure defaults. Do not add speculative features, needless wrappers or dependencies that do not deliver measurable value.

**DRY rule.** Flag duplication in code, documentation, configuration, variables, tasks or procedures when you find it, and propose consolidation into one authoritative source.

---

## 2. Evidence and qualification vocabulary

### 2.1 Evidence classification

Use these labels for every material technical claim.

| Label | Meaning |
|---|---|
| **Verified** | Established by observed test or runtime evidence. State the version and context. |
| **Documented** | Established by authoritative vendor documentation. Cite it. |
| **Source-derived** | Established by inspecting actual source code or configuration. State the revision. |
| **Unverified** | Not yet established. |

### 2.2 Qualification states

Proposed → Implemented → Source-verified → Syntax-validated → Unit-tested → Integration-tested → Runtime-verified → Independently reproduced → Production-qualified.

A state applies only to the platform, version, execution context and configuration it was observed on. A demonstration does not establish production readiness. Repeated job success does not establish idempotency.

---

## 3. Documentation standard

### 3.1 Model

Documentation follows [Diátaxis](https://diataxis.fr/), supplemented with governance and evidence records.

| Diátaxis type | Purpose | Location in this layout |
|---|---|---|
| Tutorial | Learning-oriented | Optional; `docs/tutorials/`, created on first use |
| How-to | Task-oriented | `docs/operations/` |
| Reference | Information-oriented | `docs/reference/` |
| Explanation | Understanding-oriented | `docs/architecture/` |
| Governance (supplement) | Scope, status, decisions, risk | `docs/PROJECT-CONTRACT.md`, `MILESTONES.md`, `BACKLOG.md`, `architecture/decisions/` |
| Qualification (supplement) | Pass/fail criteria and evidence | `docs/qualification/` |

### 3.2 Rules

- One requirement has one authoritative location. Other documents link to it.
- One operational procedure per task. Competing runbooks are not allowed.
- Executable source (playbooks, roles, inventories, `argument_specs`, manifests) defines actual configuration. Documentation explains purpose, usage, constraints and ownership. It references executable configuration instead of copying values.
- Every active document is listed in [`INDEX.md`](INDEX.md). The index check in `tests/` enforces this.
- Before creating a document, check `INDEX.md` for an existing owner. Extend that document rather than creating a new one.
- Create a document or directory only when it has substantive content. The starter set is the minimum.
- Write in precise, active language. Use tables and diagrams where they improve understanding.
- Update affected documentation in the same change as the functional change.
- Never silently rewrite evidence or approved decisions. Supersede instead: mark the old record superseded, link the replacement, and move retired documents to `docs/archive/` with a dated note.
- Command examples must be runnable as written, or clearly marked as illustrative.

### 3.3 Optional documents

| Document | Create when |
|---|---|
| `docs/reference/PROFILES.md` | The project supports more than one capability or configuration profile |
| `docs/operations/INSTALLATION.md` / `CONFIGURATION.md` | The matching section of `OPERATIONS.md` outgrows it; move the section and leave a link |
| `docs/qualification/evidence/` | The first evidence record is filed |
| `docs/archive/` | The first document is superseded |
| `docs/tutorials/` | A learning-oriented walkthrough is needed |

### 3.4 Independent reproduction

Documentation is a tested deliverable. A qualified engineer unfamiliar with the developer's environment must be able to reproduce the declared capability from the repository, the documented prerequisites, approved infrastructure, authorized credentials, the documented procedure and the defined verification criteria. Documentation completeness is not reproduction. Claim reproduction only after it has happened, and record it in `docs/qualification/`.

---

## 4. Repository layout

### 4.1 Physical layout

```text
.
├── ansible.cfg                  # Only project-level Ansible config. Must stay at repository root.
├── ansible-navigator.yml        # CLI execution through the approved EE
├── inventory/<env>/hosts.yml    # One directory per environment
├── inventory/<env>/group_vars/  # Inventory-relative variables: the only group_vars location
├── inventory/<env>/host_vars/
├── playbooks/                   # Entry-point playbooks only; logic lives in roles
├── roles/<role>/                # Project roles; found through roles_path in ansible.cfg
├── tests/                       # Local validation harness
├── docs/                        # See INDEX.md
└── aap/                         # Optional: controller configuration-as-code (section 6.2)
```

### 4.2 Layout rules and rationale

| Rule | Rationale | Evidence |
|---|---|---|
| `group_vars/` and `host_vars/` live **only** under `inventory/<env>/`. There are none at the repository root or under `playbooks/`. | Ansible loads these directories only next to the inventory source or next to the playbook. Root-level directories are silently ignored when playbooks are in `playbooks/`. One location also gives one precedence tier, so there is no conflict between inventory-relative and playbook-relative values. | **Verified** on ansible-core 2.16.20, 2.18.20 and 2.20.11 (template evidence M00 and `tests/layout_probe.sh`) |
| `ansible.cfg` sits at repository root and sets `roles_path = roles`. | Ansible requires `roles_path` when playbooks live in a subdirectory. A relative path resolves against the config file's directory. AAP uses only a project-root `ansible.cfg`. | **Documented** (Ansible *Sample setup*; AAP *Tips and tricks*); **Verified** (resolution) |
| Without `ansible.cfg`, role resolution fails with "role not found". | Fail closed, not silent | **Verified** |
| No file at `requirements.yml`, `requirements.yaml`, `collections/requirements.yml` or `roles/requirements.yml`. | AAP project sync auto-installs from these paths, and project-installed collections take precedence over EE content regardless of version. That would bypass the reviewed EE. | **Documented** (AAP 2.7) / **Source-derived** (upstream AWX `project_update.yml`) |
| A development-only dependency manifest, if needed, lives at `requirements/dev-collections.yml` and is labelled non-runtime. | It is outside the auto-install paths. | — |
| Repo-local collections, when unavoidable, live in `collections/ansible_collections/` and `ansible.cfg` sets `collections_path`. | Requires tier-6 approval (section 5.1). Whether AAP honors this path is **Unverified** (template backlog). | **Verified** on CLI |

### 4.3 Environment-neutral content

The template and every reusable role contain no environment-specific values. That means no real hostnames, domains, IP addresses, enclave or site identifiers, accounts or credentials. Use placeholders: `example.com` / `example.org` (RFC 2606) and `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` (RFC 5737). Environment values belong only in the project's `inventory/<env>/` and in approved secret stores.

---

## 5. Ansible engineering standard

### 5.1 Content selection

| Tier | Content | Approval |
|---|---|---|
| 1 | Red Hat Ansible Certified Content | Not required |
| 2 | Ansible Validated Content (not supported by Red Hat; curated) | Not required; record it in `COMPATIBILITY.md` |
| 3 | Vendor-backed collections, including vendor-involved community collections | **Owner approval** |
| 4 | Mature, maintained community collections | **Owner approval** |
| 5 | `ansible.builtin`, supported APIs, native CLI | Not required |
| 6 | Custom modules, plugins, scripts | **Owner approval** plus a documented gap (functionality, security, supportability, reproducibility, observability or provenance) |

- Use `ansible.builtin` for general tasks. Do not introduce `community.general` when a native or more specific supported module exists.
- Assess support status, maintenance activity, provenance, version compatibility, security, licensing, transitive dependencies and maintenance burden. Record the assessment in an ADR.
- Every collection in use appears in `docs/reference/COMPATIBILITY.md` with version, tier, source and the execution context that supplies it.

### 5.2 Playbooks and roles

**Do:**
- Use FQCNs for every module, role and plugin.
- Give tasks names that describe the actual operation.
- Keep entry-point playbooks thin; logic lives in small, cohesive roles.
- Use declarative modules.
- Validate role inputs with `meta/argument_specs.yml`.
- Use handlers for service restarts.
- Scope `become` to the tasks that need it.
- Target inventory groups explicitly.
- Ensure check mode behaves correctly or is explicitly unsupported.

**Do not:**
- Write monolithic playbooks, needless wrapper roles or deep `include_*` chains.
- Use `set_fact` chains to work around precedence.
- Hardcode identities in portable roles.
- Use `shell`/`command` where a module exists.
- Rely on undocumented execution behavior.

When `command` is required, use the `argv` form, not shell interpolation, and set `changed_when` from actual output. Use `failed_when`, `until`/`retries`/`delay`, timeouts and `block`/`rescue`/`always` to reflect real behavior, never to silence warnings or make a failed operation look successful.

### 5.3 Variables

| Convention | Rule |
|---|---|
| Naming | `<role_name>_<purpose>` for role variables; `<project>_<purpose>` for project-wide variables |
| Defaults | `roles/<role>/defaults/main.yml` holds only safe, non-environment defaults and is the **effective** source of default values. A required security input has **no** default. An `argument_specs` `default:` is documentation only and must equal `defaults/main.yml`. Ansible imposes this duplication, and `tests/role_contract_check.yml` guards it. |
| Validation | `meta/argument_specs.yml` declares type, required, choices and description. A missing required input fails before any task runs. |
| Single value | One authoritative value per requirement. It lives in `inventory/<env>/group_vars/` or `host_vars/`. Do not redefine it in playbook `vars:`, `vars_files` or `set_fact`. |
| Documentation | `docs/reference/INPUTS.md` lists each input: name, type, required, default, allowed values, scope, owner, security classification, validation and failure behavior. It references `argument_specs` instead of restating defaults. |
| Secrets | Secrets come from Ansible Vault, AAP credentials or an approved secrets manager. Never from plain-text vars. See `SECURITY.md`. |

### 5.4 Idempotency

A second run against a compliant system reports `changed=0`. `tests/` verifies this for the starter playbook, and projects extend it.

A workflow that is intentionally non-idempotent, such as manufacturing an immutable artifact, documents the following in `DESIGN.md`:
- why it is non-idempotent
- transaction boundaries and submission identity
- duplicate-execution risk and concurrency restrictions
- evidence, recovery and retention behavior

### 5.5 Delegation, execution context and privilege

Document in `DESIGN.md` where every module executes (controller or EE, managed host, delegate) and with which identity.

- `delegate_to` changes the target host. Connection variables come from the **delegated host's** inventory entry.
- AAP custom credentials that inject through `extra_vars` do **not** establish a delegated connection identity.
- Do not add Machine credentials to work around a misunderstood connection or delegation problem. Fix the inventory or credential contract.
- `run_once` executes on the first host in the batch. Document it wherever the result is shared.

### 5.6 Dependencies and execution contexts

The approved execution environment (EE) is the single authoritative runtime dependency set for both AAP and CLI.

| Context | Supplies ansible-core and collections | Defined in |
|---|---|---|
| AAP job | Approved EE image | The EE's own repository; referenced by digest in `COMPATIBILITY.md` |
| Standalone CLI | The **same** EE through `ansible-navigator` (`ansible-navigator.yml`) | Same |
| Development without an EE | Pinned venv, labelled development-only; not qualifying evidence for AAP | `requirements/dev-collections.yml` if needed |
| Managed host | OS packages and Python on the target | `COMPATIBILITY.md` |

Do not assume one ansible-core version across contexts. Red Hat KB 6970696 states that RHEL AppStream `ansible-core` is included to run Red Hat-provided content. Its support scope for project content on RHEL 10 is **Unverified** (only the KB summary was read). Confirm it before qualifying a non-EE context. AAP 2.7 defaults to ansible-core 2.16 and offers EE streams for 2.16, 2.18 and 2.20 (**Documented**, AAP life cycle). Pin EE images by digest.

---

## 6. AAP standard

### 6.1 One implementation

CLI and AAP consume the same playbooks, roles, inventory variables, input contracts, validation and acceptance criteria. AAP orchestrates; it never gets a forked copy of automation.

### 6.2 Controller configuration-as-code

When a project manages controller objects (organizations, projects, inventories and sources, EEs, credentials and credential types, job and workflow templates, surveys, schedules, instance groups, RBAC):

- Prefer tier 1: `ansible.platform` / `ansible.controller` certified collections.
- `infra.aap_configuration` is tier 2 (Validated, not supported by Red Hat). Its use must be recorded in `COMPATIBILITY.md` with its version.
- Keep definitions under `aap/`. Reuse existing approved resources and never create duplicates.
- Credentials are referenced by name. Values are never stored in the repository.

### 6.3 Controller API administration

Use PowerShell against the supported Controller API where CLI/API administration is chosen. Requirements:
- explicit JSON request bodies
- approved token authentication (token from a secret store, never echoed)
- validated HTTPS
- exact resource IDs
- read-before-write reconciliation
- post-change readback
- exact SCM revision verification
- explicit job status and outcome validation

Verify API fields against the version-specific API schema (`/api/controller/v2/…` `OPTIONS`) rather than assuming them.

### 6.4 Launch controls

- Restrict launch-time `extra_vars` when a survey or predefined inputs meet the requirement.
- Disabling concurrent jobs on one template does not serialize CLI runs or other templates. Document shared-resource serialization and recovery in `DESIGN.md`.
- Project sync installs nothing (section 4.2). The job must honor the project `ansible.cfg`; acceptance verifies this. As defense in depth, consider disabling content download in the job settings. Upstream AWX names these settings `AWX_ROLES_ENABLED` and `AWX_COLLECTIONS_ENABLED` (**Source-derived**, upstream only).
- Host-key checking must be on for jobs. Upstream AWX defaults `ANSIBLE_HOST_KEY_CHECKING` to `False` (**Source-derived**). Verify the AAP behavior and set the variable through the supported job-environment setting, with `known_hosts` supplied from an approved source (`SECURITY.md` §2). This is **Unverified** on AAP 2.7.

---

## 7. Testing and qualification

### 7.1 Layers

| Layer | In the template baseline | Otherwise |
|---|---|---|
| Static validation, syntax, lint | Yes | — |
| Security (prohibited settings, required settings, auto-install paths) | Yes; covers a subset of `SECURITY.md` §2 | Review |
| Contract, negative, regression, documentation integrity, idempotency | Yes, for the example role and the layout | Projects extend them for their roles |
| Unit, integration, Molecule | No | Project-specific; adding a dependency needs approval |
| Runtime acceptance, security validation, recovery, independent reproduction | No | Project-specific, defined in `ACCEPTANCE.md` §2 |

The baseline checks and their pass criteria are listed only in [`qualification/ACCEPTANCE.md`](qualification/ACCEPTANCE.md) §1. Run them locally with `tests/run-local.sh`. CI is optional and never the only gate.

### 7.2 Test definition

Every acceptance test in `docs/qualification/ACCEPTANCE.md` states:
- requirement under test
- preconditions
- execution context
- input and procedure
- expected result
- pass/fail criteria
- evidence
- cleanup
- known limitations

Tests check outcomes, not return codes. Negative tests check that the failure message is actionable and that protected resources are untouched.

---

## 8. Troubleshooting and escalation

1. Identify the exact failing condition and preserve the evidence.
2. Inspect existing configuration and precedence, using consolidated read-only diagnostics.
3. Establish the likely cause from evidence.
4. Research supported corrections: vendor docs, release notes, `ansible-doc`, version-specific source and API schemas.
5. Explain what will change before retrying, and get approval where `CONTRIBUTING.md` requires it.
6. Test the affected behavior and record the outcome.

Never retry an unchanged failed operation. After **two** unsuccessful attempts at the same failure, contradictory evidence or unclear vendor behavior, stop and request independent review.

A review request includes:
- objectives and product versions
- repository and exact revision
- constraints and security requirements
- sanitized evidence and prior attempts
- precise questions and acceptance criteria

Track each finding's disposition. Do not implement review findings without approval.

---

## 9. Template lifecycle and adoption

| Item | Rule |
|---|---|
| Versioning | The template is versioned with SemVer git tags (`vMAJOR.MINOR.PATCH`). MAJOR: an incompatible layout or requirement change. MINOR: a new requirement or starter file. PATCH: clarification or fix. |
| Recording | Each generated project records the adopted version in `PROJECT-CONTRACT.md` (`Standard version`) and in ADR-0001. |
| No automatic sync | GitHub template generation creates a single commit with unrelated history, so updates never flow automatically (**Documented**, GitHub). Do not add sync automation that could overwrite project decisions. |
| Identifying affected projects | Search projects for their recorded `Standard version` below the new release. |

**Adoption procedure** (per project, on branch `chore/adopt-v<new>`, merged by PR). Steps 2 and 3 are **mutating** in the working copies only:

1. Read the template release notes (`.template/CHANGELOG.md` in the template repository) between the recorded version and the target.
2. In a clone of the template, list and export the changes, excluding the template's own records:
   ```bash
   git diff --stat v<old> v<new> -- . ':!.template'
   git diff --binary v<old> v<new> -- . ':!.template' > adopt.patch
   ```
3. In the project, apply with a three-way merge. Exclude each path the project removed at initiation, and list every exclusion in the adoption ADR:
   ```bash
   git apply --3way --exclude='roles/example/*' --exclude='inventory/example/*' \
     --exclude='tests/negative_missing_input.yml' adopt.patch
   git status --short
   ```
   - `git apply` is atomic. One path it cannot place aborts the whole patch, even after it has printed "Applied patch … cleanly" for other files (**Verified**). Confirm the result with `git status`.
   - The three-way merge uses the template blobs recorded in the project's initial commit (**Documented**, `git apply --3way`). Do not squash or rewrite that commit.
   - A conflict (`UU`) means the release touches something the project changed. Keep the project decision and record it in the adoption ADR, or supersede the decision with a new ADR. Never resolve by taking the template side without an ADR.
   - After resolving, `git add` the files and run `git diff --cached --check`. It must print nothing; it reports leftover conflict markers, including in Markdown, which no other check sees.
4. Update `Standard version` in `PROJECT-CONTRACT.md`, and add an ADR recording the adoption with a disposition for every changed path: applied, kept project decision, or excluded.
5. Run `tests/run-local.sh` and attach the output to the PR.

# Contributing

This document owns the development workflow: branches, commits, pull requests, review, approval, release and rollback. Engineering requirements are in [`docs/STANDARD.md`](docs/STANDARD.md). Security requirements are in [`SECURITY.md`](SECURITY.md).

## 1. Approval and change control

The owner named in `docs/PROJECT-CONTRACT.md` must explicitly approve:
- a change of architecture or of an approved approach
- scope expansion or a change to acceptance criteria
- new technology dependencies, or third-party content in tiers 3, 4 or 6 (`STANDARD.md` §5.1)
- new or changed operational code, playbooks, scripts or configuration meant to be applied or merged
- destructive or irreversible operations, and production infrastructure changes
- changes to security controls
- milestone closure and promotion to production

Read-only diagnostics, research, source inspection and illustrative examples need no approval. Do not re-request approval for a decision already recorded in `PROJECT-CONTRACT.md`, an ADR or `MILESTONES.md`.

Record every approval where it can be traced: PR approval, an ADR, or an entry in `MILESTONES.md` with date and scope. A standing (blanket) approval is valid only within the scope recorded for it.

## 2. Branches

| Branch | Purpose |
|---|---|
| `main` | Protected known-good line. Changes arrive only by pull request. |
| `feat/<topic>`, `fix/<topic>`, `docs/<topic>`, `chore/<topic>` | One logical change each |

Never force-push `main`. Never rewrite published history except for secret removal under `SECURITY.md` §1.

## 3. Commits

Format:

```text
<type>(<scope>): <imperative summary, ≤ 72 chars>

<why the change is needed; what it changes; evidence or test run>

Refs: <milestone, backlog or ADR IDs>
```

`type` is one of `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `security`. One logical change per commit. A commit that changes behavior also updates the affected documentation.

## 4. Pull requests

Every PR uses `.github/pull_request_template.md` and must:
- reference the milestone, backlog item or ADR it implements
- include the output of `tests/run-local.sh`, or the subset run, stating why it is a subset
- label each claim Verified, Documented, Source-derived or Unverified
- state which operations are read-only, mutating or destructive
- list known limitations and new backlog entries

The owner merges. Merge is the explicit integration decision.

## 5. Local validation

```bash
tests/run-local.sh
```

The checks it runs, their prerequisites and their pass criteria are listed only in [`docs/qualification/ACCEPTANCE.md`](docs/qualification/ACCEPTANCE.md) §1. CI may mirror these checks, but it never replaces them.

## 6. Releases and rollback

- Releases are annotated SemVer tags on `main` (`git tag -a vX.Y.Z -m "<summary>"`).
- Every release has a changelog entry and the validation output for the tagged revision.
- **Rollback** means returning to the last known-good tag. Revert the offending commits on a branch (`git revert <sha>`) and merge by PR, or redeploy the known-good tag. Do not delete or move a published tag.

## 7. Issues

Use the issue forms in `.github/ISSUE_TEMPLATE/`. An issue or backlog entry records work; it does not authorize implementation.

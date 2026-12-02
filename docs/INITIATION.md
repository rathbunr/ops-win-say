# Project Initiation

This document owns the procedure for starting a new project from the template: the checklist and the reusable AI initialization prompt.

## 1. Checklist

Work on a branch (`chore/initiate`) and merge by PR. Every step is **mutating** in the new repository only.

| # | Step | Done when |
|---|---|---|
| 1 | Generate the repository: on GitHub, use **Use this template** (default branch only), or `gh repo create <owner>/<name> --private --template <owner>/enterprise-project-template --clone` | Repository exists |
| 2 | Remove the template's own project records: `git rm -r .template` | `.template/` absent |
| 3 | Rewrite `README.md` as the project's overview and navigation; drop the template notice and the `.template/` row | README describes this project |
| 4 | Record the adopted standard: fill ADR-0001 (template tag and commit, status `Accepted` once the owner approves) and `Standard version` in `PROJECT-CONTRACT.md` | Both match; ADR-0001 is `Accepted` |
| 5 | Complete `PROJECT-CONTRACT.md` §§1–9 with the owner | Owner approves; approval recorded in §12 |
| 6 | Set `MILESTONES.md` → M00 and the next authorized action | Register populated |
| 7 | Replace the example inventory with real environments under `inventory/<env>/` | No `inventory/example/` unless kept intentionally; `tests/harness.env` no longer points at it |
| 8 | Replace or remove `roles/example`, `playbooks/site.yml` content, the `example` section of `INPUTS.md` and `tests/negative_missing_input.yml`. Point `tests/harness.env` at the project's local converge scenario (local-connection hosts only) and negative tests, or empty them with the reason recorded. | No example content left unintentionally; `harness.env` matches the project |
| 9 | Set the EE image digest in `ansible-navigator.yml` and fill `COMPATIBILITY.md` | No `REPLACE_WITH_APPROVED_DIGEST` remains |
| 10 | Resolve every placeholder: `grep -rn --exclude=INITIATION.md 'TODO(init)' .` | No matches, or each remaining one justified in the PR |
| 11 | Run `tests/run-local.sh` and attach the output to the PR | `RESULT: all checks passed`; every `SKIP` justified in the PR |

## 2. Reusable AI initialization prompt

Paste into a new AI session that has access to the generated repository:

```text
You are working in <owner>/<repo>, generated from enterprise-project-template.

1. Follow AGENTS.md. Read the documents in its section 1 order before doing anything else,
   and report the revision you read.
2. Our task is project initiation: docs/INITIATION.md section 1, steps 2-11.
3. Business objective (draft): <one paragraph>.
   Known requirements, constraints and exclusions: <bullets>.
   Target environments and platforms: <list, or "to be determined">.
4. Draft PROJECT-CONTRACT.md sections 1-9 and the M00 entry in MILESTONES.md from this input.
   Ask me only for information the repository and this prompt do not contain.
   Label assumptions explicitly.
5. Do not implement automation until I approve the contract. Work on branch chore/initiate,
   and open a PR with the tests/run-local.sh output.
```

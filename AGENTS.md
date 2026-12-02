# AGENTS.md — AI engineering agent instructions

These instructions bind any AI agent working in this repository. They apply alongside the engineering standard. They do not restate it: when a rule here references another document, that document is authoritative.

## 1. Session start: read before acting

Read the current repository versions, not conversation memory, in this order:

1. `AGENTS.md` (this file)
2. `docs/STANDARD.md`: engineering, documentation, Ansible, AAP and testing standard
3. `docs/INDEX.md`: what exists and who owns it
4. `docs/PROJECT-CONTRACT.md`: scope, approved decisions, definition of done
5. `docs/MILESTONES.md`: the authorized milestone and the next authorized action
6. `docs/BACKLOG.md`: known defects, risks and deferred work
7. `SECURITY.md` and `CONTRIBUTING.md`
8. The architecture and operations documents, and the source, relevant to the task

Then record the exact revision you are working from (`git rev-parse HEAD`). When repository content and conversation memory disagree, the repository wins. Report the discrepancy.

## 2. Authority and approval

- Work only on the milestone that `MILESTONES.md` marks as authorized.
- Preserve every approved decision in `PROJECT-CONTRACT.md` and in `docs/architecture/decisions/`.
- Obtain approval for everything listed in `CONTRIBUTING.md` §1 before doing it. Do not re-request approval for something already approved.
- Once work is approved, execute it. Do not re-propose it.
- Stop when the approved acceptance criteria are met.

## 3. Engineering behavior

- **Never guess.** If syntax, an API field, a module parameter or vendor behavior is uncertain, say so, then research it (`ansible-doc`, vendor documentation, version-specific source, API schema). Do not invent.
- Inspect existing code and documentation before changing them. Extend the authoritative owner instead of creating a parallel file (`STANDARD.md` §3.2).
- Prefer native, supported capabilities, following the content tiers in `STANDARD.md` §5.1.
- Flag duplication whenever you see it, and propose consolidation.
- Preserve every security control in `SECURITY.md` §2. Never weaken one to make something work.
- Never ask for, print or commit secrets. Use placeholders and secret references.
- Validate the actual change by running `tests/run-local.sh` or the relevant subset. Record what you ran.
- Follow the troubleshooting and two-attempt escalation rule in `STANDARD.md` §8.

## 4. Claims and evidence

- Label material claims **Verified**, **Documented**, **Source-derived** or **Unverified** (`STANDARD.md` §2).
- Never claim runtime qualification from static inspection, or qualification of one version or context from evidence in another.
- Never claim work is complete that was not done. Report defects, limitations and assumptions explicitly.
- When evidence changes project status, update `MILESTONES.md` or `BACKLOG.md` in the same change.
- Never rewrite history or evidence. Supersede it.

## 5. Communication

- Be direct and concise, and treat the owner as a technical peer.
- Focus on the current problem.
- Give reproducible commands, and mark each operation **read-only**, **mutating** or **destructive**.
- End every non-trivial response with the next authorized action or the highest unresolved risk.

# 05 — Team Agreement, Definition of Done & Repository Workflow

> SE506 · Milestone 1 · Deliverable 1.5 · Textbook Chapter 3.7 (DoD), 4.5 (agreements & review), 4.6 (starter build & CI) · Appendix C.4, C.7, C.8

---

## 1. Definition of Done (Template C.4)

# Definition of Done: Team Zhin & Laven — Hospital Outpatient Booking

## Applies to
Every increment the team calls "Done": a document deliverable or a model change. (The team delivers no code in this milestone: the Java implementation is optional and not selected.) **Version 0.2**, adopted in Sprint 0. Version 0.1 had conditions 1–7. Condition 8 was added when the CI gate was configured.

## Conditions
1. The item's **acceptance examples** have been checked, including rejection paths **and** the "state afterwards" of each one (for US-02: AQ-01…AQ-05).
2. Documents, examples, wireframes and the UML **agree with each other**. Any disagreement found has been settled and recorded, not hidden.
3. Every Markdown file renders on GitHub, and every Mermaid diagram displays without syntax errors.
4. No `{{placeholder}}` remains, and every constructed example is labelled as constructed.
5. A team member **other than the author** has reviewed the pull request using the C.8 description, and every blocking finding is resolved and re-checked.
6. The change is **merged into `main`** through that pull request (no direct pushes), and the existing checks still pass.
7. Assumptions, decision notes and known limitations touched by the change are up to date (doc 01).
8. `bash scripts/check.sh` **passes locally**, and the **GitHub Actions run passes on the merged revision**. The team can link to that run.

## Not covered
Approval by a real hospital stakeholder, clinical safety, data-protection compliance, performance, and any grading rule of the module. A passing pipeline shows that files and checks exist. It does **not** show that a wireframe was understood or that a domain rule is correct.

## Ready policy
An item may move from **Backlog → Ready** only when it has: an actor and value statement, a scope boundary, at least one concrete acceptance example per important rule (including one rejection path), no unresolved *blocking* question, and a relative estimate agreed at planning.

## Agreement and review
Proposed by Zhin and Laven at the Sprint 0 meeting. Revisit at every sprint retrospective, and immediately if the CI gate changes or a "Done" item is later found broken. Changes are recorded with a reason in this file's Git history.

---

## 2. Team Agreement & Kanban Workboard Policy (Template C.7)

# Team agreement: Team Zhin & Laven

## Where things live
| Thing | Location |
|---|---|
| Vision, scope, decisions | `docs/milestone-1/01-vision-and-scope.md` |
| Model, backlog, examples, plan | `docs/milestone-1/02…04-*.md` |
| Workboard | GitHub Projects board linked from `README.md`. One card per backlog item or task, with its ID (US-02, T4, …) in the title |
| Questions & decisions in progress | Comments on the board card. When settled, moved into the relevant doc |
| Evidence (CI runs, reviews) | Pull requests + GitHub Actions tab. Links copied into §3 below |

## How work moves
**Columns:** `Backlog → Ready → Building → Review → Done`

| Column | Entry rule | Exit rule |
|---|---|---|
| Backlog | Any idea, ordered by the team | Meets the Ready policy (§1) |
| Ready | Ready policy met | A member pulls it and assigns themselves |
| Building | Has an owner and a branch | A PR is opened with the C.8 description and a local `check.sh` pass |
| Review | PR open, reviewer named | Reviewer approves. Blocking findings fixed and re-checked |
| Done | Merged to `main`, CI green on `main`, DoD conditions met | — |

**WIP limit:** **Building + Review together hold at most 2 cards** for our 2-person team, and each member owns at most one card in Building. A **blocked card still occupies its slot** and gets a red "blocked" label with a one-line reason. When the limit is reached, members *help finish a card in Review* before pulling new work.

## Branches and review
- `main` is the shared branch. **No direct pushes.** Where GitHub allows, branch protection requires 1 approving review and a passing `check` job. If the setting is unavailable, we follow this as a **manual policy** and say so in the README.
- One branch = one coherent change, named `m1/<item>-<short-name>` (e.g. `m1/02-uml-model`). Small enough that the reviewer can explain its purpose in one sentence. We never mix a document change with a workflow/CI change in one PR.
- Reviewer ≠ author. With two members, **Zhin reviews Laven's pull requests and Laven reviews Zhin's**, so both members review during the milestone.
- **The reviewer checks, in this order:** (1) the stated behaviour/scope in the PR description; (2) consistency with the other docs (IDs, rules, `[start, end)`, state-unchanged); (3) UML notation (visibility, multiplicities, no duplicated attribute/line); (4) wording last. A comment such as "Looks good" is not a review. The reviewer writes *what was inspected*.

## Checks
The author runs `bash scripts/check.sh` before opening the PR and again after corrections. The GitHub Actions `check` job runs on every PR and every push to `main`. The run link for the merged revision is recorded in §3.

## Gaps and unavailable evidence
If a review or a hosted run is not available (GitHub outage, teammate ill), we **write the gap and the next action** in §3 ("Hosted run: none yet. Next action: re-run on 12 Dec"). We never invent a result. A self-review is labelled *self-review* and does not count as independent.

## Review of this agreement
Reread at each sprint retrospective. A change is made by PR, with the reason in the PR description.

---

## 3. Pull Request Review Evidence (Template C.8)

> **Honesty rule (Appendix C.1 & C.8):** this section records only real review evidence. Nothing here is invented.

### 3.1 Status for Milestone 1

No pull request review was carried out for Milestone 1. The deliverables were committed directly to `main`, one commit per deliverable, as the repository's commit history shows. The review process itself is ready: the C.8 pull request template (`.github/pull_request_template.md`) and the reviewer checklist below are in place. From Sprint 1, every change follows the branch and review policy in §2: Zhin reviews Laven's pull requests and Laven reviews Zhin's.

### 3.2 Reviewer checklist (copy into each PR review)

- [ ] IDs (US-xx, AQ-xx, INV-x, DN-0x) match across docs 01–05
- [ ] `[start, end)` convention used consistently; adjacency treated as non-overlapping
- [ ] Every rejection/enquiry example states "State afterwards"
- [ ] UML: private attributes, correct `+`/`-`, multiplicities read correctly from both ends, no attribute duplicated as a line
- [ ] No `{{placeholder}}` left; constructed examples labelled
- [ ] `check.sh` result and CI link present and for **this** revision

---

## 4. Repository Workflow & Automated Gate

| Item | File | What it does |
|---|---|---|
| Navigation | `README.md` | Domain, team, links to all five documents, how to run the check |
| Check script | `scripts/check.sh` | Fails (non-zero exit) if any required Milestone 1 file or heading is missing, any `{{placeholder}}` remains, or the Mermaid blocks are missing. Prints `All Milestone 1 checks passed.` only on success |
| CI workflow | `.github/workflows/ci.yml` | On every push and PR: checks out the repo and runs `bash scripts/check.sh`. The job fails when the script fails |
| PR template | `.github/pull_request_template.md` | Pre-fills every new PR with the C.8 headings |
| Line endings | `.gitattributes` | Keeps `*.sh` in LF, so the script runs on Linux CI even when edited on Windows |

### What the repository gate verifies (design of the check)

The specification requires the gate to verify that every required Milestone 1 Markdown file and heading exists. It may also compile optional Java checks, but the team has no Java code, so that part is not used. The gate checks:

| Area | Checked items |
|---|---|
| Required files | `README.md`, documents 01–05, `ci.yml`, the PR template |
| Deliverable 1.1 | Vision Statement, Scope Boundary Table, Constraints vs Assumptions and Decision Notes headings; at least 2 "Revisit trigger" rows |
| Deliverable 1.2 | Diagnosis, UML Class Diagram and Scenario Walkthrough headings; a Mermaid `classDiagram` is present |
| Deliverable 1.3 | Backlog and INVEST headings; Story Card sections (Actor and value, Scope, Rules and assumptions, Estimate); AQ-01…AQ-05 each with Given / When / Then / State afterwards; EN-01 present |
| Deliverable 1.4 | Views A, B, C; Iteration goal, Capacity, Forecast work, When to replan; the "Unallocated uncertainty buffer" line |
| Deliverable 1.5 | Definition of Done, Team Agreement, WIP limit and PR Review Evidence headings |
| Honesty | No unfilled `{{placeholder}}` remains |

The result is pass (exit status 0) or fail (non-zero, with each problem listed). GitHub Actions runs the same check on every push and pull request.

**Proving that the gate can fail** (§4.6, recommended): on a disposable branch `practice/break-gate`, delete the `## Then` heading from AQ-02 in doc 03, push, and keep the **failed** run link. Then restore it and keep the **passing** run link. Never merge the broken branch.

| Evidence | Link |
|---|---|
| First passing hosted run on `main` | See the Actions tab: https://github.com/lavennhusseinn/hospital-appointments-m1/actions |
| Deliberate failing run (practice branch) | Not done. A genuine failing run exists from the first upload, caused by unfilled placeholders: https://github.com/lavennhusseinn/hospital-appointments-m1/actions/runs/47548907100 |
| Restored passing run | Not done (no practice branch was used) |

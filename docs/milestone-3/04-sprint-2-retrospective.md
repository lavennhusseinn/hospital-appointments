# 6. Sprint 2 Review, Pull Request Evidence & Retrospective

*Specification mapping: Deliverable 3.4 · Textbook Chapter 10.9 · Templates C.8, C.12*

> **Honesty rule (Appendix C.1).** Links, commits and review findings below are taken from the repository. The hours in Section 6.2 are **effort estimates made by the team after the sprint, not a time log**, as in Milestone 2.

## 6.1 What carried over from Milestone 2

| **Open item from Milestone 2** | **Sprint 2 action** | **Status** |
|---|---|---|
| The check gate never ran: .github/workflows/ci and pull_request_template had no file endings | Rename to ci.yml and pull_request_template.md; add check-layers.sh; link one green and one deliberately red run | Renamed in [pull request 5](https://github.com/lavennhusseinn/hospital-appointments/pull/5) on 31 December 2026; the check now passes on every pull request. check-layers.sh and its failing fixtures come with 03-layered-package-architecture.md |
| Only one qualifying PR review (PR 3) | Section 6.3: two reviews planned on dependency directions and on state-transition completeness | Done for Milestone 2: [pull request 6](https://github.com/lavennhusseinn/hospital-appointments/pull/6) was the second qualifying review. Milestone 3 reviews: Section 6.3 |
| PR 1 was merged without a review | Team rule: no merge without a written review | Followed in pull requests 5 to 13, except pull request 4 (documentation only, by team decision) |
| All reviews were written by Laven | Zhin reviews Laven's pull requests in Sprint 2 | Done: Zhin reviewed pull requests 6, 8 and 9 in Milestone 2, and pull request 12 in Milestone 3 |
| Files 03 and 04 of docs/milestone-2 missing | Add them before Milestone 3 files | Done: [pull request 6](https://github.com/lavennhusseinn/hospital-appointments/pull/6) and [pull request 7](https://github.com/lavennhusseinn/hospital-appointments/pull/7) |
| Feedback from Dr. Polla on Milestone 2 | Record each point and the change made (rubric criterion 5) | No written feedback on Milestone 2 had been received when this file was written (1 January 2027). Each point and the change made will be added here when it arrives |


## 6.2 Sprint 2 plan, capacity and actual hours

Milestone 2 (Section 5.4) forecast US-03 for Sprint 2 and warned that the Milestone 3 requirements might change the order. They did: the specification asks for an adapter, the State pattern and the layered architecture. US-03 is kept as a small read-only query inside the layer model, and the US-04 decisions became the state model. Capacity is as in Sprint 1: 18 hours, 3 reserved for coordination.

| **Task** | **Work**                                                         | **Owner** | **Forecast (h)** | **Actual (h)**                     | **Done (DoD)?**                    |
|----------|------------------------------------------------------------------|-----------|------------------|------------------------------------|------------------------------------|
| G1 | Repair and extend the check gate, prove it can fail | Laven | 1.5 | 2.5 | Yes: [pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12) (third CI step) |
| G2 | Adapter model, translation table, DN-03, Decorator (Section 2) | Zhin | 2 | 4 | Yes: [pull request 10](https://github.com/lavennhusseinn/hospital-appointments/pull/10) |
| G3 | Strategy vs State, transition table, state UML (Section 3) | Zhin | 2 | 4.5 | Yes: [pull request 11](https://github.com/lavennhusseinn/hospital-appointments/pull/11) |
| G4 | AAA specs: AD, BK, DC, ST (Sections 2.6, 3.5) | Laven | 2.5 | 4 | Yes: [pull request 10](https://github.com/lavennhusseinn/hospital-appointments/pull/10) and [pull request 11](https://github.com/lavennhusseinn/hospital-appointments/pull/11) |
| G5 | Packages, matrix, metrics, check-layers.sh, LC tests (Section 4) | Laven | 2 | 5 | Yes: [pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12) |
| G6 | ADR-001 (Section 5) | Zhin | 1 | 2 | Yes: [pull request 13](https://github.com/lavennhusseinn/hospital-appointments/pull/13) |
| G7 | Peer reviews, both ways (Section 6.3) | Both | 1.5 | 3 | Yes: four reviews, Section 6.3 |
|  | Selected |  | 12.5 | 25 (estimate) |  |

Reserved for coordination: 3. Unallocated buffer: 2.5 (18 − 3 − 12.5). **Estimated effort after the sprint: 25 hours against 12.5 forecast** (Zhin about 12, Laven about 13, with G7 split evenly). The biggest overruns were G5 (the layer check needed test fixtures, because there is no Java source) and G3 (23 state tests). **Replan rule:** if G1 is not done in Week 7, G7 starts anyway and G6 moves to Week 9; tests and reviews are not cut.

![Figure 6.1](images/figure-6-1.png)

*Figure 6.1. Planned Sprint 2 timeline (Weeks 7 to 9). In practice the four pull requests were opened and merged on 1 January 2027 (Section 6.4).*

## 6.3 Pull request review records (Template C.8)

The specification asks for reviews that inspect **package dependency directions** and **State transition completeness**. Records 1 and 2 cover the two required review types. Records 3 and 4 list the other Milestone 3 reviews. Every Milestone 3 pull request was reviewed in writing before it was merged.

![Figure 6.2](images/figure-6-2.png)

*Figure 6.2. The review flow planned for each Milestone 3 document: one document per pull request, a C.8 review, a fix, a re-check, then the merge.*

### 6.3.1 Review record 1: package dependency directions

| **C.8 field**       | **Record**                                                                                                                                                                               |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Link | [pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12) (m3/03-layers) |
| Author and reviewer | Laven (author), Zhin (reviewer); merged by Zhin |
| Review focus        | Does every class in Figure 4.2 appear exactly once in the table of Section 4.1? Does any arrow break the matrix? Is the root package the only exception? Do LC-02 and LC-03 really fail? |
| Checks run | GitHub Actions on [pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12): check.sh, check-layers.sh and test-check-layers.sh, green after the fixes; LC-01 to LC-07 all pass ([checks](https://github.com/lavennhusseinn/hospital-appointments/pull/12/checks)) |
| Concrete finding | (1) The matrix allows ui → domain for result values only, but check-layers.sh forbade only ui → infrastructure, so a screen importing AppointmentStore or a policy would pass and bypass the application layer. (2) The five fixture files had no .java extension, so their names did not match file 03 |
| Improvement made | (1) [d535abb](https://github.com/lavennhusseinn/hospital-appointments/commit/d535abb) forbids ui → hospital.domain.port and hospital.domain.policy and adds test LC-07, which fails as intended; [3e19878](https://github.com/lavennhusseinn/hospital-appointments/commit/3e19878) updates the matrix and test table. (2) [226ef3c](https://github.com/lavennhusseinn/hospital-appointments/commit/226ef3c) to [749b8da](https://github.com/lavennhusseinn/hospital-appointments/commit/749b8da) rename the fixtures to .java |

### 6.3.2 Review record 2: State transition completeness

| **C.8 field**       | **Record**                                                                                                                                                                              |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Link | [pull request 11](https://github.com/lavennhusseinn/hospital-appointments/pull/11) (m3/02-strategy-state) |
| Author and reviewer | Zhin (author), Laven (reviewer); merged by Laven |
| Review focus        | Are all 5 × 4 state-operation pairs in the table? Does each rejection keep the state? Is every boundary (08:29/08:30, 08:59/09:00, 09:29/09:30) tested? Does any class expose a setter? |
| Concrete finding | The check-in boundary was tested on one side only: 09:30 (too late) had a test, but 09:29, the last minute when check-in is still allowed, had none |
| Improvement made | [c6da451](https://github.com/lavennhusseinn/hospital-appointments/commit/c6da451) adds ST-23: at 09:29, checkIn moves the appointment to CHECKED_IN (23 state tests in total) |

### 6.3.3 Other Milestone 3 reviews

| **Record** | **Pull request** | **Author → reviewer** | **Finding** | **Improvement** |
|---|---|---|---|---|
| 3 | [pull request 10](https://github.com/lavennhusseinn/hospital-appointments/pull/10) (m3/01-adapter) | Zhin → Laven | Approved without change requests | None needed; merged by Laven |
| 4 | [pull request 13](https://github.com/lavennhusseinn/hospital-appointments/pull/13) (m3/04-adr) | Zhin → Laven | The ADR named "Section 4", "Section 4.2" and "Figure 4.4" with no links; on GitHub there is no report to look them up in | [08f906a](https://github.com/lavennhusseinn/hospital-appointments/commit/08f906a) links every reference to the repository files |

### 6.3.4 Reviewer checklist for Milestone 3

- No new import breaks the Permitted-Dependency Matrix, and check-layers.sh is green

- Every new class appears in Figure 4.2 and the allocation table

- The adapter translates every reply and failure in one row of Section 2.3, and never throws to its caller

- Every state-operation pair has a row, and every rejection leaves the state unchanged

- Boundaries are tested on both sides; final states reject everything

- IDs (R, CP, DN, AD, BK, DC, ST, LC) agree between documents and diagrams

## 6.4 Sprint 2 retrospective (Template C.12)

| **C.12 field**                          | **Record**                                                                                                                                                                                                                                                                                         |
|-----------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Period and evidence | Sprint 2, Weeks 7 to 9. Evidence: commit history, pull requests and Actions runs of the sprint. Meeting date: 1 January 2027, after [pull request 13](https://github.com/lavennhusseinn/hospital-appointments/pull/13) was merged |
| What helped | One document per pull request with a written review found a real defect in three of four reviews: the 09:29 boundary ([pull request 11](https://github.com/lavennhusseinn/hospital-appointments/pull/11)), the ui → domain.port gap ([pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12)) and the missing links ([pull request 13](https://github.com/lavennhusseinn/hospital-appointments/pull/13)). The fixture tests made the layer check provable without any Java code ([pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12)) |
| What hurt | The GitHub web upload cannot create nested folders, so the fixtures were created one file at a time and lost their .java extension ([pull request 12](https://github.com/lavennhusseinn/hospital-appointments/pull/12) needed 17 commits). All four pull requests were opened and merged on one day instead of across Weeks 7 to 9, so there was no time for a second round of feedback |
| Actions from the Sprint 1 retrospective | 1\. Rename the two files and link a passing and a failing run: done; renamed in [pull request 5](https://github.com/lavennhusseinn/hospital-appointments/pull/5), and failure is proven in every run by LC-02, LC-03, LC-06 and LC-07 · 2. No merge without a written review; Zhin reviews: done, Section 6.3 · 3. One document per pull request: done for pull requests 11 to 13; [pull request 10](https://github.com/lavennhusseinn/hospital-appointments/pull/10) also carried the short overview 00 |
| The one improvement for Sprint 3 | Open one pull request per week during the sprint, so each review's findings can shape the next document |
| Actions agreed (at most three) | 1\. Open at least one pull request per week of Sprint 3 (both, every Thursday) · 2. Upload changes with several files or folders through GitHub Desktop, not the web upload (Laven, Week 10) · 3. Record Dr. Polla's Milestone 2 and 3 feedback in Section 6.1 when it arrives (Zhin, within a week of receiving it) |

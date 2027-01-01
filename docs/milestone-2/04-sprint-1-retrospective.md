# 5. Deliverable 2.4: Sprint 1 Review, Pull Request Evidence & Retrospective

Specification mapping: Deliverable 2.4 · Textbook Chapter 7.8 · Templates C.6, C.8, C.12

**Honesty rule (Appendix C.1).** This section uses records that exist in the team’s repository, read on 1 January 2027. The effort figures in Section 5.2 are estimates, and the section says so. A field in bold square brackets has no record yet and must come from the team.

## 5.1 Workboard against the Definition of Done

The README has no link to a project board, so Figure 5.1 is rebuilt from the branches and pull requests. It shows the board on 31 December, before the merges of that evening. The table below is the current state. The Done column holds only work that was merged into main.

![Figure 5.1](images/figure-5-1.png)

*Figure 5.1. Sprint 1 workboard, rebuilt from the repository as read on 31 December 2026. The columns are those of the team agreement.*

| **Task** | **Planned work**      | **What the repository shows**                                                                      | **Status**                                 |
|----------|-----------------------|----------------------------------------------------------------------------------------------------|--------------------------------------------|
| T1       | Query contract        | AvailabilityQuery and AppointmentReader in 02-interfaces-and-dip.md, merged with [pull request 3](https://github.com/lavennhusseinn/hospital-appointments/pull/3) (596103b) | Done |
| T2       | UML model and trace   | Before and after models in 01-smells-and-solid-model.md, merged with pull request 3 | Done |
| T3       | AAA specifications    | 03-tdd-and-test-doubles.md, reviewed and merged with [pull request 6](https://github.com/lavennhusseinn/hospital-appointments/pull/6) (5c49213) | Done |
| T4       | Extend the check gate | Workflow files renamed in [pull request 5](https://github.com/lavennhusseinn/hospital-appointments/pull/5) (462e5bd); the check then ran and passed on pull request 3. Extended to Milestone 2 by the pull request that adds this file | Done in part |
| T5       | Peer review           | Pull request 3 reviewed by Laven (finding fixed, re-checked). Pull request 6 reviewed by Zhin (finding fixed, re-checked) | Done |
| T6       | Walkthrough rehearsal | Planned before the in-class walkthrough | Not done yet |

**Result.** T1, T2, T3 and T5 now meet the Definition of Done. T4 is complete once the extended check is merged, and T6 happens before the walkthrough. Pull request 3 against each condition:

| **No.** | **Condition of the Definition of Done (short form)**   | **Pull request 3**                               |
|---------|--------------------------------------------------------|--------------------------------------------------|
| 1       | Acceptance examples checked, with the state afterwards | Met. The desk-check record is in 03, Section 4.4.4 |
| 2       | Documents, examples, wireframes and UML agree          | Met. The ISP finding was fixed and the diagrams were added |
| 3       | Markdown and diagrams display on GitHub                | Met. Checked on GitHub after the merge |
| 4       | No placeholder left, constructed data labelled         | Met for files 01 and 02                          |
| 5       | Reviewed by another member, findings re-checked        | Met. Laven re-checked d476950 and approved |
| 6       | Merged into main, checks still pass                    | Met. Merged on 31 December 2026 (596103b) |
| 7       | Assumptions and decision notes up to date              | DN-02 needs the update of Section 1.6            |
| 8       | check.sh passes and a hosted run is linked             | Met. The check ran on the pull request and passed ([Actions](https://github.com/lavennhusseinn/hospital-appointments/actions)) |

## 5.2 Effort against the Milestone 1 forecast

The forecast was 18 hours available, 3 reserved for coordination, 12 selected and 3 as a buffer. The team did not log time during the sprint, and the repository does not record hours. The figures below are therefore **effort estimates** made after the sprint: the person-hours that this work takes a two-person team, judged from what each member did and from the commit history. They are not a time log.

| **Task** | **Work** | **Owner** | **Forecast (h)** | **Effort (h)** | **Difference** |
|---|---|---|---|---|---|
| T1 | Query contract | Laven | 2 | 2.5 | +0.5 |
| T2 | UML model and trace | Zhin | 3 | 4 | +1 |
| T3 | AAA specifications (TC-01 to TC-20) | Laven | 2.5 | 4 | +1.5 |
| T4 | Check gate (setup by Laven 1 h, file rename fix by Zhin 0.5 h) | Laven, Zhin | 0.5 | 1.5 | +1 |
| T5 | Peer review (pull request 3 by Laven 1.5 h, pull request 6 by Zhin 1.5 h) | Both | 2 | 3 | +1 |
| T6 | Walkthrough rehearsal | Both | 2 | 0 (not yet held) | −2 |
| New | Smell diagnosis and SOLID model (Section 2) | Zhin | Not planned | 5 | +5 |
| New | Interfaces and Composition Root, with the ISP fix (Section 3) | Zhin | Not planned | 4 | +4 |
| New | TDD episodes and test doubles (Sections 4.1 to 4.3, 4.5) | Laven | Not planned | 3 | +3 |
| New | Further UML views and UI/UX screens (Sections 3.6, 6) | Both (3 h each) | Not planned | 6 | +6 |
|  | **Selected work** |  | **12** | **33** | **+21** |
|  | Coordination (planning, meetings, merging) | Both | 3 | 3.5 | +0.5 |
|  | **Total** |  | **15 of 18** | **36.5** | **+21.5** |

| **Person** | **Available** | **Effort** | **Main work** |
|---|---|---|---|
| Zhin | 9 | 19.75 | UML model, SOLID model, interfaces, check fix, review of pull request 6, half of the diagrams |
| Laven | 9 | 16.75 | Query contract, AAA tests, TDD and doubles, check setup, review of pull request 3, half of the diagrams |

**What the numbers show.** The planned tasks T1 to T5 took 15 hours against 10 forecast, an overrun of 50%, mostly in the AAA tests, the UML model and the check gate. T6 has not happened yet. The real gap comes from work the Milestone 1 plan did not contain. The SOLID model, the interfaces, the test doubles and the extra diagrams were added by the Milestone 2 requirements and took 18 hours. In total the sprint needed about twice the 18 hours available, and the work ran past the sprint into late December.

**Lessons for Sprint 2.** (1) Plan against the whole milestone specification, not only the story slice. (2) Log hours while working, so the next comparison uses a time log instead of estimates. (3) When new requirements arrive in the sprint, replan at once instead of absorbing them into the buffer.

## 5.3 Pull request review records (Template C.8)

Figure 5.2 shows what happened in the repository during Sprint 1. All times are local.

![Figure 5.2](images/figure-5-2.png)

*Figure 5.2. Timeline of real events in the repository (local time, December 2026).*

### 5.3.1 Review record 1: pull request 3, SOLID contracts

| **C.8 field**               | **Record**                                                                                                                                           |
|-----------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------|
| Link                        | [https://github.com/lavennhusseinn/hospital-appointments/pull/3](https://github.com/lavennhusseinn/hospital-appointments/pull/3)                     |
| Author and reviewer         | Zhin (author), Laven (reviewer)                                                                                                                      |
| Problem                     | Milestone 2 needs the smell diagnosis and the SRP / OCP / LSP model, and the repository did not have them                                            |
| Change                      | Adds 01-smells-and-solid-model.md. A later commit also adds 02-interfaces-and-dip.md                                                                 |
| Checks run                  | After pull request 5 repaired the workflow, the branch was updated and the GitHub Actions check ran and passed                                       |
| Review focus                | One owner for each rule, the BookingPolicy contract against R-3 to R-5, and the arrows in Figure 2.2                                                 |
| What the reviewer checked   | Ownership of R-1 to R-10, the contract P1 to I3 against R-3, R-4 and R-5, and the arrows of Figure 2.2                                               |
| Concrete finding (blocking) | AppointmentReader had three operations, but AvailabilityQuery calls only forDoctor. The client depended on methods it does not use, which breaks ISP |
| Improvement made            | Commit d476950 leaves only forDoctor in AppointmentReader and moves countActiveFor and all to AppointmentStore                                       |
| Limits                      | Design only. The reviewer re-checked the fix and approved. Merged on 31 December 2026 (596103b)                                                      |

![Figure 5.3](images/figure-5-3.png)

*Figure 5.3. Sequence diagram of the review of pull request 3, from the records on GitHub.*

### 5.3.2 Review record 2: pull request 2, Sprint 1 risks

| **C.8 field**             | **Record**                                                                                                                       |
|---------------------------|----------------------------------------------------------------------------------------------------------------------------------|
| Link                      | [https://github.com/lavennhusseinn/hospital-appointments/pull/2](https://github.com/lavennhusseinn/hospital-appointments/pull/2) |
| Author and reviewer       | Zhin (author), Laven (reviewer, approved)                                                                                        |
| Problem                   | The Sprint 1 plan has a buffer but does not say which risks it covers                                                            |
| Change                    | Adds a list of four risks to 04-wireframes-and-plan.md                                                                           |
| What the reviewer checked | The risks against the capacity plan, the calendar and the replan rules                                                           |
| Concrete findings         | Three suggestions: give each risk an owner, say what happens when the buffer is spent (RK-3), and add the UML model to RK-4      |
| Improvement made          | Commit 1297b57 makes all three changes. The pull request was then merged                                                         |
| Limits                    | This is a review of planning text. It did not check a SOLID contract or the completeness of AAA tests                            |

### 5.3.3 Review record 3: pull request 6, AAA test completeness

The specification asks for at least two reviews that checked SOLID contracts or AAA test completeness. Record 1 checked SOLID contracts. Record 3 checked AAA completeness. Record 2 is a real review on another subject. This review was also written by Zhin, so reviews now go in both directions.

| **C.8 field**            | **Record** |
|--------------------------|------------|
| Link                     | [https://github.com/lavennhusseinn/hospital-appointments/pull/6](https://github.com/lavennhusseinn/hospital-appointments/pull/6) |
| Author and reviewer      | Laven (author), Zhin (reviewer) |
| Problem                  | Milestone 2 needs the two TDD episodes, the AAA test table and the test doubles in the repository |
| Change                   | Adds 03-tdd-and-test-doubles.md with Figures 4.1 to 4.8 |
| Checks run               | GitHub Actions check on the pull request |
| Review focus             | Does every branch in Figure 4.7 have a test? Does every refused booking also check the state and the messages? Is every limit tested on both sides? |
| Concrete finding         | R-2 (a slot stays on one calendar day) was tested only on the enquiry (TC-06 c). No booking test used a slot that crosses midnight, so book() could miss the same-day check and every test would still pass |
| Improvement made         | Commit 099b0e8 adds TC-16 c: book(P1, D1, 23:45, 00:15 next day) gives INVALID_PERIOD and the clock is never read. One row is added to the mutation table. The reviewer re-checked, and the pull request was merged (5c49213) |
| Limits                   | Design only. The tests are traced on the UML model, not run |

### 5.3.4 Reviewer checklist for Milestone 2

- [ ] Each client uses every operation of the interface it receives
- [ ] A new policy requires nothing more, returns nothing less and has no side effect (P1 to P3, Q1 to Q5, I1 to I3)
- [ ] No domain class names an adapter, System.out or the system time
- [ ] Every test has one Act, and checks the result, the state and the messages
- [ ] Every limit is tested on both sides of the boundary
- [ ] IDs (R, CP, SM, TC) agree between the documents and the diagrams

## 5.4 Sprint 2 forecast (proposal)

This forecast is a draft for the team to confirm at planning. It assumes the same capacity as Sprint 1. The Milestone 3 requirements may change the order.

**Proposed goal.** The receptionist can list a patient’s active appointments (US-03), and every change reaches main through a reviewed and automatically checked pull request.

| **Person** | **Hours available** | **Status**                                    |
|------------|---------------------|-----------------------------------------------|
| Zhin       | 9 (as in Sprint 1)  | Planned |
| Laven      | 9 (as in Sprint 1)  | Planned |

| **No.** | **Work**                                                                                   | **Owner** | **Person-hours** |
|---------|--------------------------------------------------------------------------------------------|-----------|------------------|
| F1      | Repair the check gate (EN-01), extend it to Milestone 2, and prove that it can fail        | Laven     | 1.5              |
| F2      | Finish the open reviews and merge the Milestone 2 documents                                | Both      | 2                |
| F3      | US-03: story card, acceptance examples and AAA tests                                       | Laven     | 3                |
| F4      | US-03: read-only query and its narrow reader interface in the UML model, and its screen    | Zhin      | 3                |
| F5      | US-04: decide who may cancel, the states and the effect on the active count. No design yet | Zhin      | 1                |
| F6      | Peer review, with each member reviewing the other                                          | Both      | 2                |

Selected: 12.5 person-hours. Reserved for coordination: 3. Unallocated buffer: 2.5 (18 − 3 − 12.5). US-04 has 8 points and open questions, so only its decisions are planned.

**When to replan.** If F1 is not finished in the first week, or if one task grows by more than 2 hours, the team cuts F5 first. Tests and reviews are not cut.

## 5.5 Sprint 1 retrospective (Template C.12)

The observations come from the repository. The actions are proposals. They become the team’s actions when both members agree to them in the retrospective meeting.

**Period and evidence brought.** Sprint 1, with repository records from 5 to 31 December 2026: the commit history, pull requests 1 to 6 with their reviews, and the Actions page. Meeting date: 1 January 2027 (short online call, Zhin and Laven).

| **Observation**                   | **Evidence**                                                                                                                                                                                            | **Proposed action**                                                         |
|-----------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------|
| Review improves the design        | [Pull request 3](https://github.com/lavennhusseinn/hospital-appointments/pull/3): an ISP problem was found and corrected before the merge                                                               | Keep the first checklist item of Section 5.3.4 for every interface          |
| The automatic check has never run | The Actions page shows no run. The files .github/workflows/ci and .github/pull_request_template have no .yml and .md ending, so GitHub does not use them. check.sh reports both as missing (2 problems) | Rename both files, then link one passing run and one failing run on purpose |
| Not every change was reviewed     | [Pull request 1](https://github.com/lavennhusseinn/hospital-appointments/pull/1) was merged two minutes after it was opened, without a review                                                           | No merge without a written review                                           |
| Reviews go in one direction       | All reviews were written by Laven. Zhin is the author of all three pull requests                                                                                                                        | Laven opens the next pull request and Zhin reviews it                       |
| One pull request became too large | Pull request 3 is described as Deliverable 2.1, but it also contains Deliverable 2.2                                                                                                                    | One document per pull request, as the team agreement says                   |
| Effort was about twice the capacity | Section 5.2: 36.5 estimated hours against 18 available, because the Milestone 2 work was not in the plan | Plan against the whole milestone specification and log hours while working |
| One more change was merged without review | [Pull request 4](https://github.com/lavennhusseinn/hospital-appointments/pull/4) (Milestone 1 documents and figures) was merged by its author, by team decision, because it only brought the files in line with the Milestone 1 report | Allowed only for documentation updates that change no rule; say so in the pull request |

**Process note.** Which way of working helped, and which one hurt? Reviewing each other’s pull requests found two real problems before they reached main: the ISP problem in pull request 3 and the missing cross-midnight test in pull request 6. What hurt was leaving most of the uploads and reviews to the last day (31 December). In Sprint 2 we log hours while working and open each pull request as soon as one document is ready, so reviews can start earlier.

**The one improvement for Sprint 2.** Repair the check gate first (F1). Both the Definition of Done and the pull request descriptions rely on a check that has never run. Until it runs, condition 8 cannot be met for any task.

**Actions agreed (at most three).**

| **Proposed action**                                                       | **Owner**               | **Date and status**                        |
|---------------------------------------------------------------------------|-------------------------|--------------------------------------------|
| 1\. Rename the two files and link a passing and a failing run             | Zhin (done in pull request 5) | Renamed on 31 December 2026; passing run done; failing run still to link |
| 2\. No merge without a written review. Zhin reviews the next pull request | Both                    | Done: Zhin reviewed pull request 6 (31 December 2026) |
| 3\. One document per pull request                                         | Both                    | Followed in pull requests 5 and 6 |

**Last retrospective’s actions.** Milestone 1 recorded two next steps. “Every change goes through a pull request” was followed in Sprint 1, but pull request 1 had no review. “Prove that the gate can fail” was not done.

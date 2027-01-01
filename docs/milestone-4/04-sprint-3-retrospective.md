# 6. Sprint 3 Review Records & Retrospective

*Specification mapping: Repository file docs/milestone-4/04-sprint-3-retrospective.md · Templates C.8, C.12*

**Honesty rule (Appendix C.1).** Links, commits and review findings below are taken from the repository. The hours in Section 6.1 are **effort estimates made by the team after the sprint, not a time log**, as in Milestones 2 and 3.

## 6.1 Sprint 3 plan and actual hours

The capacity is the same as in Sprints 1 and 2: 18 hours, 3 of them reserved for coordination. The forecast was made at the start of the sprint; the actual hours are estimates made after it.

| **Task** | **Work**                                     | **Owner** | **Forecast (h)** | **Actual (h)**    | **Done?**             |
|----------|----------------------------------------------|-----------|------------------|-------------------|-----------------------|
| H1       | Pin the legacy report: CH-01 to CH-13, SD-01 | Laven     | 1.5              | 3                 | Yes: PR \#15          |
| H2       | Smells, seam and refactoring plan            | Zhin      | 1.5              | 3                 | Yes: PR \#15          |
| H3       | Flow metrics from the repository             | Laven     | 1                | 2.5               | Yes: PR \#16          |
| H4       | Impact analysis and CR-01 model              | Zhin      | 2.5              | 5                 | Yes: PR \#16          |
| H5       | Boundary tests and journeys                  | Laven     | 2.5              | 4.5               | Yes: PR \#17          |
| H6       | Pipeline, flag and rollback plan             | Laven     | 1                | 2                 | Yes: PR \#17          |
| H7       | ADR-002 and screens                          | Zhin      | 1.5              | 3                 | Yes: PR \#18 and \#19 |
| H8       | Peer reviews, both ways                      | Both      | 1.5              | 3                 | Yes: Section 6.3      |
|          | **Selected**                                 |           | **13**           | **26 (estimate)** |                       |

Buffer: 2 hours (18 − 3 − 13). If CR-01 takes longer than planned, H7 is shortened first. Tests and reviews are not cut. **Estimated effort after the sprint: 26 hours against 13 forecast** (Zhin about 12.5, Laven about 13.5, with H8 split evenly). The biggest overruns were H4 (the CR-01 model has 13 figures) and H5 (15 boundary tests and 4 journeys).

![Figure 6.1](images/figure-6-1.png)

*Figure 6.1. Planned Sprint 3 order of work (Weeks 10 to 12). In practice the Milestone 4 pull requests (15 to 19) were opened and merged on the evening of 1 January 2027 (Section 6.4).*

## 6.2 Pull request reviews found in the repository

Milestone 2 describes the reviews of pull requests 2, 3 and 6. The repository holds these others:

| **PR** | **Reviewer** | **What the record says**                                                                                                                           | Time to merge (after approval or fix) |
|--------|--------------|----------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------|
| 5      | Laven        | “Approved”. No finding                                                                                                                             | 9 seconds                             |
| 7      | Laven        | Checked the hours, links and process note. No finding                                                                                              | 45 seconds                            |
| 8      | Zhin         | Checked the screen flow, the seven screens and the messages against OutcomeType. No finding                                                        | 23 seconds                            |
| 9      | Zhin         | “Approved!”. No finding                                                                                                                            | 14 seconds                            |
| 10     | Laven        | Approved without change requests. No finding                                                                                                       | Not in git                            |
| 11     | Laven        | ST-23 was missing: the 09:29 check-in boundary had no test. Fixed in c6da451                                                                       | Merged 3.7 min after the fix          |
| 12     | Zhin         | ui → domain.port was not forbidden by check-layers.sh, and five fixtures had no .java ending. Fixed in d535abb and 226ef3c to 749b8da; LC-07 added | Merged 6.3 min after the last fix     |
| 13     | Laven        | ADR-001 named report sections with no links. Fixed in 08f906a                                                                                      | Merged 4.5 min after the fix          |
| 14     | Zhin         | Checked the review records against PR 10 to 13. No finding                                                                                         | Not in git                            |

The approvals of pull requests 5, 7, 8, 9, 10 and 14 are real, but they name no concrete improvement. The reviews of pull requests 11, 12 and 13 each found a real defect, which a fixing commit then repaired. That is the standard for the two C.8 records below.

## 6.3 Pull request review records for Sprint 3 (Template C.8)

Record 1 is the CR-01 review and record 2 the boundary review, the two reviews the rubric asks for. Section 6.3.3 lists the other Sprint 3 reviews. Every Sprint 3 pull request was reviewed in writing before it was merged.

| **C.8 field**       | **Review record 1: CR-01 model and ADR-002**                                                                                                                                                                                                                                   |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Link                | [pull request 16](https://github.com/lavennhusseinn/hospital-appointments/pull/16) (02-flow-metrics-and-change-impact.md) and [pull request 18](https://github.com/lavennhusseinn/hospital-appointments/pull/18) (ADR-002)                                                                                                                                                                                           |
| Author and reviewer | Zhin (author), Laven (reviewer); merged by Laven                                                                                                                                                                                                                               |
| Problem             | CR-01 asks for a third tier with an external approval. The Milestone 3 model has no place for it                                                                                                                                                                               |
| Change              | Adds the gate, three ports and their adapters to the model. It does not change BookingPolicy or PolicyFacts                                                                                                                                                                    |
| Checks run          | GitHub Actions on both pull requests: check.sh, check-layers.sh and test-check-layers.sh, green at merge                                                                                                                                                                       |
| Review focus        | Is the order of checks 4, 5 and 6 the same in the text, in Figure 3.6 and in RB-02 and RB-03? Does any new arrow break the matrix? Does each port have one client that uses all of it?                                                                                         |
| Concrete finding    | PR 16: Figure 3.11 drew the gate as one flow (flag → specialty → match), hiding that check 5, the tier policy, runs between the two gate calls. PR 18: the table of alternatives did not match Figure 5.1 (option D never named), and Status, Date and Review were still empty |
| Improvement made    | Commit [6472cfb](https://github.com/lavennhusseinn/hospital-appointments/commit/6472cfb) explains the two gate operations and where check 5 runs. Commit [2695c56](https://github.com/lavennhusseinn/hospital-appointments/commit/2695c56) names option D, marks the variants, fills the fields and links the references                                                                                                           |
| Limits              | Design only. The tests are traced on the model, not run                                                                                                                                                                                                                        |

| **C.8 field**       | **Review record 2: boundary tests and journeys**                                                                                                                                                                                                                        |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Link                | [pull request 17](https://github.com/lavennhusseinn/hospital-appointments/pull/17) (03-boundary-tests-flag-and-cicd.md, check-layers.sh, LC-08)                                                                                                                                                                                            |
| Author and reviewer | Laven (author), Zhin (reviewer); merged by Zhin                                                                                                                                                                                                                         |
| Problem             | The file and the HTTP client can fail in ways that no unit test shows                                                                                                                                                                                                   |
| Change              | Adds BT-01 to BT-15, J-01 to J-04, the flag and rollback plan, and the pipeline                                                                                                                                                                                         |
| Checks run          | GitHub Actions: check.sh, check-layers.sh and test-check-layers.sh (LC-01 to LC-08), green at every commit                                                                                                                                                              |
| Review focus        | Does each row of the failure contract in Section 4.2 have a test? Does each journey check the store and the messages, and not only the text? Does any test replace the parser or the HTTP client?                                                                       |
| Concrete finding    | The text said BT-11 to BT-14 ask the real client the same questions as AD-01 to AD-11, but AD-11 (OK\|P4\|03, the staff code, must give INVALID_RECORD) had no boundary test. CR-01 edits the code table to add 04, which is exactly when 03 could be mapped by mistake |
| Improvement made    | Commit [72a1c41](https://github.com/lavennhusseinn/hospital-appointments/commit/72a1c41) adds case d) to BT-13: OK\|P4\|03 gives INVALID_RECORD                                                                                                                                                                                                   |
| Limits              | The local server stands for Hospital IT. Its behaviour is an assumption                                                                                                                                                                                                 |

**Other Sprint 3 reviews.** [pull request 15](https://github.com/lavennhusseinn/hospital-appointments/pull/15) (00 overview and 01 legacy, Laven → Zhin): the file paths held hidden zero-width characters copied from Word and were not links, and the overview pointed to an Appendix B that does not exist on GitHub. Commit [500fe48](https://github.com/lavennhusseinn/hospital-appointments/commit/500fe48) fixed both files. [pull request 19](https://github.com/lavennhusseinn/hospital-appointments/pull/19) (05 UI/UX, this file, check.sh and README, Laven → Zhin): reviewed in the pull request itself.

### Reviewer checklist for Milestone 4

- [ ] No characterisation test was changed in a refactoring commit
- [ ] SD-01 is pinned and logged, and not repaired on the way
- [ ] BookingPolicy, PolicyFacts and the two old policies are unchanged
- [ ] “No approval” and “not readable” lead to different outcomes everywhere
- [ ] Each new limit, date and time is tested on both sides
- [ ] The flag is OFF in the delivered file
- [ ] IDs (R, SM, CH, RP, RG, RB, BT, J) agree between text, tables and figures

## 6.4 Sprint 3 retrospective (Template C.12)

The observations below come from the repository, so they can be checked. What the team felt, decided and agreed can only come from the meeting.

| **C.12 field**              | **Record**                                                                                                                                                                                                      |
|-----------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Period and evidence brought | Repository records from 5 December 2026 to 1 January 2027: 19 pull requests and their reviews, and the check runs. Sprint 3 work itself: pull requests 15 to 19, opened and merged on 1 January 2027 from 20:09 |
| Meeting                     | 1 January 2027, after pull request 18 was merged. Zhin and Laven                                                                                                                                                |

| **Observation**                                         | **Evidence**                                                                             | **Proposed action**                                                                       |
|---------------------------------------------------------|------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------|
| A finished fix waited 18.3 days for its second review   | PR 3, Figure 3.2                                                                         | Ask for the second look by name. Open longer than 2 days means first topic of the meeting |
| Work is delivered in one batch at the end               | 12 of 14 merges on 31 December and 1 January; Milestone 3 in one afternoon (PR 10 to 14) | Open a branch on the first day of a task                                                  |
| Some approvals have no finding                          | PR 5, 7, 8, 9, 10 and 14 had none; PR 11, 12 and 13 each found a real defect             | Each review answers the three focus questions of its C.8 record                           |
| The gate failed once, by accident                       | Runs \#51 and \#52 red on PR 12; merged only after run \#53 was green                    | Done: the red runs are linked in Section 3.2. The open action from Milestone 1 is closed  |
| Milestone 3 reached the repository only on the last day | PR 10 to 14, all on 1 January                                                            | Open the branch of each Milestone 4 file when its work starts, not when it is finished    |

| **C.12 field**                             | **Record**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
|--------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Process note: what helped, what hurt       | Helped: every one of the four content reviews (PR 15 to 18) found a real defect, and a fixing commit repaired it. Creating the LC-08 fixture before the new test script kept PR 17 green, the lesson of red runs \#51 and \#52. Hurt: Milestone 4 was again delivered in one evening, so the Sprint 2 action of one pull request per week was not met. Twice a file from an older package was uploaded (PR 15 and PR 18), which cost an extra fixing commit                                                                                                                             |
| The one improvement for the next iteration | Open the first pull request of each milestone in its first week, so the reviews can shape the later documents                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| Actions agreed (at most three)             | 1\. First pull request of the next milestone in its first week (both) · 2. Keep one current package folder and delete older downloads before uploading (Zhin, at once) · 3. Record Dr. Polla’s Milestone 4 feedback when it arrives (Zhin, within a week of receiving it)                                                                                                                                                                                                                                                                                                               |
| Actions of the last retrospective          | Sprint 1: action 1, both files were renamed in PR 5; a real red run now exists (runs \#51 and \#52 on PR 12). Action 2: reviews go both ways (PR 6, 8, 9, 12 and 14 by Zhin). Action 3: one document per pull request, followed in PR 6 to 8 and 11 to 13. Sprint 2 (Milestone 3, Section 6.4): 1. at least one pull request per week not done, Milestone 4 again came in one evening · 2. multi-file uploads through GitHub Desktop not done; files and folders were dragged into the browser upload instead, which worked (PR 15) · 3. record Dr. Polla’s feedback: done, Section 1.6 |

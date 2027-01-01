# 3. Agile Flow Metrics & Change-Impact Analysis

*Specification mapping: Deliverable 4.2 · Textbook Chapter 12 (Sections 12.1 to 12.7) · Figure 14.1*

## 3.1 Measurement contract (§12.1)

The numbers below come from the GitHub records of the team repository, read on 1 January 2027 at 18:10 local time, after pull request 14 was merged. The repository has no issue and no project board with dates, so a pull request (PR) is the only unit that has exact times. The contract follows method RM-12 of the textbook.

| **Field**                  | **Our definition**                                                                                                                   |
|----------------------------|--------------------------------------------------------------------------------------------------------------------------------------|
| Question                   | Where does our work wait, and what should we change in the next sprint?                                                              |
| Unit and population        | One pull request into main. All 14 pull requests of the repository are counted, none is left out                                     |
| Work starts (Lead Time)    | Time of the first commit in the pull request. It is the first trace of the work, not the moment when somebody began to think or draw |
| Review starts (Cycle Time) | Time when the pull request was opened                                                                                                |
| Done (both)                | Time when the pull request was merged into main                                                                                      |
| Lead Time                  | Done minus first commit                                                                                                              |
| Cycle Time                 | Done minus opened. Nights, weekends and waiting are included                                                                         |
| Throughput                 | Merged pull requests per week, weeks from Saturday 00:00 to the next Saturday 00:00                                                  |
| WIP and Work-Item Age      | Opened but not merged at the stated moment, and how long each has been open                                                          |
| Reporting interval         | 5 December 2026 00:00 up to 2 January 2027 00:00, local time (UTC+3). The last week was read on 1 January, before it ended           |
| Not measured               | Hours of effort, quality, and anything done outside the repository                                                                   |

**Limit of the start time.** Many files were drawn elsewhere and uploaded in the browser when they were finished. For those, the first commit marks the upload. Our Lead Time is therefore a lower limit of the true one. **Limit of the opening time.** For pull requests 10 to 14 the opening time is taken as the last commit before the review, because git does not store it; the error is a few minutes.

## 3.2 Flow metrics for Sprints 1 and 2 (§12.2 to 12.5)

**Raw data, local time**

| **PR** | **Content**                       | **First commit** | **Merged**   | **Lead Time** | **Cycle Time** |
|--------|-----------------------------------|------------------|--------------|---------------|----------------|
| 1      | Glossary (M1)                     | 5 Dec 21:59      | 5 Dec 22:07  | 7.8 min       | 1.8 min        |
| 2      | Sprint 1 risks (M1)               | 5 Dec 22:23      | 5 Dec 22:52  | 29.4 min      | 26.6 min       |
| 3      | SOLID model, interfaces (M2)      | 12 Dec 23:24     | 31 Dec 22:53 | 18.98 days    | 18.98 days     |
| 4      | Expanded M1 documents             | 31 Dec 22:06     | 31 Dec 22:17 | 11.4 min      | 1.2 min        |
| 5      | Repair of the check gate          | 31 Dec 22:30     | 31 Dec 22:36 | 5.4 min       | 1.8 min        |
| 6      | TDD and test doubles (M2)         | 31 Dec 22:57     | 31 Dec 23:29 | 31.3 min      | 30.6 min       |
| 7      | Sprint 1 retrospective (M2)       | 1 Jan 11:26      | 1 Jan 11:31  | 5.4 min       | 4.3 min        |
| 8      | UI/UX design (M2)                 | 1 Jan 11:37      | 1 Jan 12:08  | 31.3 min      | 24.8 min       |
| 9      | Check script and README (M2)      | 1 Jan 12:18      | 1 Jan 12:28  | 9.2 min       | 1.3 min        |
| 10     | Adapter and overview (M3)         | 1 Jan 15:54      | 1 Jan 16:07  | 12.8 min      | ≈ 5.8 min      |
| 11     | Strategy and State (M3)           | 1 Jan 16:09      | 1 Jan 16:25  | 15.6 min      | ≈ 14.3 min     |
| 12     | Layers and layer check (M3)       | 1 Jan 16:33      | 1 Jan 17:15  | 42.1 min      | ≈ 28.4 min     |
| 13     | ADR-001 (M3)                      | 1 Jan 17:30      | 1 Jan 17:48  | 17.6 min      | ≈ 16.1 min     |
| 14     | Retrospective, UI/UX, README (M3) | 1 Jan 18:00      | 1 Jan 18:09  | 8.6 min       | ≈ 4.1 min      |

| **Metric**    | **Value**                                                                                                                                                                                                       | **What it tells us**                                                                                                            |
|---------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------|
| Lead Time     | Mean 1.37 days · median 14.2 min                                                                                                                                                                                | One item decides the mean. We always give both numbers                                                                          |
| Cycle Time    | Mean 1.36 days · median 10.0 min · without PR 3: mean 12.4 min                                                                                                                                                  | Small documents pass quickly. The one big model waited 19 days                                                                  |
| Throughput    | 2, 0, 0, 12 per week. Total 14 in 4 weeks                                                                                                                                                                       | 12 of 14 items were merged in the last two days, 5 of them in one afternoon. This is a batch, not a flow                        |
| WIP           | At the end of each week: 0, 1, 1, 0. Highest value: 2, on 31 December. On 1 January one pull request was open at a time                                                                                         | The WIP limit was never the problem. The single open item simply did not move                                                   |
| Work-Item Age | PR 3: 6.0 days on 19 December, 13.0 days on 26 December. No open item on 1 January                                                                                                                              | The age showed the problem two weeks before the deadline, but nobody looked at it                                               |
| Check runs    | 59 runs up to 18:09 on 1 January. Two were red: runs \#51 and \#52 on pull request 12, after the new test LC-07 was added but before its fixture file existed. The gate held the merge until run \#53 was green | The first run was on 31 December. The gate has now failed for real and stopped a merge (runs \#51 and \#52), so it does its job |

**Cross-check with Little’s Law.** Average WIP equals throughput × average cycle time. Here 14 / 28 per day × 1.364 days = 0.68. Adding up the open time of all pull requests and dividing by 28 days also gives 0.68, so the table agrees with itself. The five new pull requests hardly change the average, because together they were open for about 70 minutes.

![Figure 3.1](images/figure-3-1.png)

*Figure 3.1. All fourteen pull requests on one time line (local time). Pull request 3 was open for 19 days. The other thirteen were merged within 31 minutes of being opened; the five Milestone 3 pull requests all on the afternoon of 1 January.*

![Figure 3.2](images/figure-3-2.png)

*Figure 3.2. Where the 18.98 days of pull request 3 went. The review finding was fixed in 7 minutes; then nothing was recorded for 18.3 days.*

![Figure 3.3](images/figure-3-3.png)

*Figure 3.3. Merged pull requests per week (bars) and open pull requests at the end of each week (orange points). Nothing was finished for two weeks while one item was open; then 12 were merged in the last week.*

**What the data says.**

- **The delay was a hand-over, not the work.** The reviewer answered PR 3 within 17 hours and the author fixed the finding 7 minutes later. Then the pull request waited 18.3 days for the second look.
- **Short cycle times are not always good news.** PR 1, 4, 5 and 9 were merged within 2 minutes of being opened. So fast a merge leaves little time for a real review.
- **Sprint 2 arrived in one afternoon.** Pull requests 10 to 14 were opened and merged on 1 January between 15:54 and 18:09, one after the other, each within 29 minutes and each with a written review. Three of the five reviews found a real defect (PR 11, 12, 13). But the work itself had been done earlier in a Word file, so its true lead time and its WIP stayed hidden from every metric above until the last day.

**What we do with it.** (1) A pull request that is open for more than 2 days is the first topic of the next meeting. (2) After a fix, the author asks the reviewer by name for the second look. (3) Milestone work goes into a branch when it starts, not when it is finished.

## 3.3 How velocity and commit counts can be misused (§12.3 and 12.6)

| **Misuse**                                | **Example from our own data**                                                                                                                                    | **Better use**                                                                    |
|-------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------|
| **Counting commits as productivity**      | PR 8 has 31 commits and PR 3 has 4. Most commits of PR 8 delete and upload the same pictures again. PR 3 holds the SOLID model of the whole system               | Use commits to trace what changed. Never compare people with them                 |
| **Turning velocity into a target**        | If the team were judged by points, US-02 (5 points) could be called 8 next time. Velocity would rise and nothing more would be delivered                         | Use velocity only inside one team, as a rough forecast, beside throughput and age |
| Calling removed or unfinished work “done” | Until the afternoon of 1 January, Milestone 3 existed only as a report. Counting it as done before pull requests 10 to 14 were merged would have hidden that gap | Done means the Definition of Done is met, including the merge                     |

## 3.4 CR-01: which assumptions hold, and which change (§12.7)

We made this list before we edited any diagram. “Holds” means that the earlier text and its tests stay valid word for word.

| **Assumption and source**                                                            | **Verdict**               | **Reason**                                                                                                                                                      |
|--------------------------------------------------------------------------------------|---------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------|
| BookingPolicy answers one question from two numbers, and is pure (M2, 2.5)           | Holds                     | Referral limits are again two numbers: 1 and 30. The approval is a different question, so it goes elsewhere                                                     |
| A new tier is one enum value, one class and one map entry (M2, 2.3)                  | Holds, with a cost        | True for the limits. The program refuses to start until the map has an entry for REFERRAL (TC-20), so nobody can forget it                                      |
| “If the referral rule is approved, PolicyFacts gets a hasReferral value” (M2, 2.6)   | **Revised**               | A yes/no value cannot say “we could not read the register”. It would also put an approval field into the facts of Standard patients. PolicyFacts stays as it is |
| The tier comes from the registry, and unknown codes are never guessed (R-11, M3 2.3) | Holds                     | One entry is added: 04 = REFERRAL. Code 03 stays invalid                                                                                                        |
| A doctor is only an ID (M1 to M3)                                                    | **Revised**               | CR-01 compares the specialty. DoctorDirectory supplies it (DN-04)                                                                                               |
| Five checks in a fixed order (M3, 1.5)                                               | **Revised**               | Two checks are inserted. The order of the old five does not change, so all earlier tests keep their result                                                      |
| One attempt, no retry, no guess when a source fails (DN-03)                          | Holds and extended        | The approval register follows the same rule (R-21)                                                                                                              |
| Expected failures are values, not exceptions (DN-02)                                 | Holds                     | The register adapter returns “not readable” with a reason                                                                                                       |
| Appointments live in memory (DN-01)                                                  | Holds, with a consequence | A restart would delete every appointment. The flag must therefore be readable without a restart (Section 4.5)                                                   |
| Approval workflow is out of scope (M1, 2.2)                                          | Partly revised            | We read approvals. Creating and approving them stays with the Referral Office                                                                                   |
| Tiers on the billing report are STANDARD and PRIORITY (legacy)                       | **Revised**               | REFERRAL reaches the else branch: SD-01                                                                                                                         |

Milestone 3 uses an assumption A-8 (a cancel happens on the patient’s request) without a definition. We keep that meaning, and new assumptions start at A-9.

| **ID** | **New assumption (temporary)**                                                                                      | **Revisit trigger**                                                           | **Owner** |
|--------|---------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|-----------|
| A-9    | Each doctor has exactly one specialty, and the small list in our system is correct                                  | A doctor with two specialties, or a hospital doctor registry                  | Zhin      |
| A-10   | A booking does not use up an approval. After A1 is completed, the same approval may be used again inside its window | The Referral Office says that one approval means one visit                    | Laven     |
| A-11   | The Referral Office replaces the whole file at once. Our system never writes to it                                  | Two offices write to the file, or records arrive more often than once an hour | Laven     |

## 3.5 Why the approval check is not in BookingPolicy

The approval depends on the patient, the doctor’s specialty, the date, the clock and a file. BookingPolicy receives only a count and a duration. Forcing the check into the policy would break its contract from Milestone 2 in three places:

- **P1 to P3, the preconditions.** The referral policy would need more than the facts that every other policy accepts.
- **I3, purity.** The same facts would give “allowed” today and “refused” tomorrow, because a file or the clock changed.
- **The closed set of answers.** PolicyDecision has no value for “the register could not be read”.

This is the same mistake as DialysisFollowUpPolicy in Milestone 2, Figure 2.6. So the rule is split. ReferralPatientPolicy keeps the limits. A new class, ReferralApprovalGate, asks three narrow ports and returns a GateDecision. The matching rule itself is in the domain, in ApprovalRecord.allows(...), and the gate only decides the order.

![Figure 3.4](images/figure-3-4.png)

*Figure 3.4. Class diagram of the change. The coordinator knows the gate, the gate knows three narrow ports, and BookingPolicy knows nothing about approvals.*

## 3.6 Change footprint of CR-01 (like Figure 14.1)

![Figure 3.5](images/figure-3-5.png)

*Figure 3.5. The footprint of CR-01 by package. Green types stay as they are (41), blue types change by a few lines (6), yellow types are new (15). Arrows show use: an edited type using a new one, or a new one using another.*

| **Existing type that changes (6)** | **The change**                                                                                         | **Kind of edit**   |
|------------------------------------|--------------------------------------------------------------------------------------------------------|--------------------|
| PatientTier                        | One new value, REFERRAL                                                                                | 1 value            |
| OutcomeType                        | REJECTED\_REFERRAL\_DISABLED, REJECTED\_NO\_VALID\_APPROVAL, REJECTED\_APPROVAL\_REGISTER\_UNAVAILABLE | 3 values           |
| LegacyPatientRegistryAdapter       | 04 leads to REFERRAL in the code table                                                                 | 1 entry            |
| BookingCoordinator                 | One more constructor argument, and two calls: isOpenFor(tier) and check(...)                           | A few lines        |
| ConsoleView                        | Words for the three new outcomes, and the approval ID on a confirmed referral                          | 3 messages, 1 line |
| HospitalBookingApp                 | Creates the policy, the gate, the HTTP client and the three other adapters                             | Wiring only        |

| **New type (15)**                                               | **Layer**      | **Responsibility**                                                                                                                     |
|-----------------------------------------------------------------|----------------|----------------------------------------------------------------------------------------------------------------------------------------|
| ReferralPatientPolicy                                           | domain.policy  | Limits of R-18. Passes the same contract checks CT-1 to CT-4 as the other policies                                                     |
| ApprovalRecord, ApprovalStatus, ApprovalLookup, Specialty       | domain.model   | One approval and its rule allows(...) · APPROVED or REVOKED · readable or not, with the records or a reason · a name as a value object |
| ApprovalRegister, DoctorDirectory, ReferralFlag                 | domain.port    | Three narrow interfaces with one operation each, owned by the domain                                                                   |
| ReferralApprovalGate, GateDecision, GateResult                  | application    | Order of the approval check, and its answer with approval ID and reason                                                                |
| FileApprovalRegister, InMemoryDoctorDirectory, FileReferralFlag | infrastructure | Adapters for the TSV file, the sample doctor list and the flag file                                                                    |
| HttpPatientRegistryClient                                       | infrastructure | The one-method registry contract over HTTP, with one attempt and a 2-second limit for the whole answer                                 |

**Untouched (41 types).** AvailabilityQuery, PatientAppointmentsQuery and AppointmentLifecycleService; BookingPolicy, PolicyFacts, PolicyDecision and the two old policies; all 10 lifecycle types; all 7 old ports; 9 model types; 7 infrastructure types. AuditingPatientDirectory is among them: referral lookups are audited without a new line, because the decorator wraps the port.

**An honest reading of these numbers.** The new behaviour is mostly in new files, which is what the open/closed principle promises. But the six edited types include the coordinator, which every booking passes through, and 15 more types are 15 more things to read. A smaller change was possible: map code 04 to STANDARD in one line. All old tests would pass, and the approval rule would simply not exist. A small footprint alone is no proof of a good design.

**Package metrics after CR-01 (method of Milestone 3, Section 4.3)**

| **Package**    | **Types** | **Abstract** | **A** | **I** | **D = \|A + I − 1\|** |
|----------------|-----------|--------------|-------|-------|-----------------------|
| domain (all)   | 41        | 12           | 0.29  | 0.00  | 0.71 (was 0.73)       |
| domain.port    | 10        | 9            | 0.90  | 0.00  | 0.10 (was 0.14)       |
| domain.model   | 15        | 0            | 0.00  | 0.00  | 1.00 (was 1.00)       |
| application    | 7         | 0            | 0.00  | 0.50  | 0.50                  |
| infrastructure | 12        | 1            | 0.08  | 1.00  | 0.08 (was 0.13)       |

Milestone 3 gave D = 0.73 for domain.model. That value belongs to the whole domain. For domain.model alone it is 1.00, before and after CR-01. The reason to accept it stays the same: value objects change rarely.

## 3.7 Behaviour of the changed design

![Figure 3.6](images/figure-3-6.png)

*Figure 3.6. Activity diagram of book(request) in Sprint 3. Checks 4 and 6 are new and do nothing for Standard and Priority/Chronic patients. The first failing check decides the outcome.*

![Figure 3.7](images/figure-3-7.png)

*Figure 3.7. Sequence diagram: P6 books D1, 09:00 to 09:30, with the flag on and approval AP-101. The coordinator asks the gate two questions and never sees a file.*

![Figure 3.8](images/figure-3-8.png)

*Figure 3.8. Communication diagram of the refusal for P7, who has no approval. The numbers give the order; the store is never asked to add anything.*

| **DN-04**          | **Take the doctor specialty from a small directory in our own system**                                                                               |
|--------------------|------------------------------------------------------------------------------------------------------------------------------------------------------|
| Choice             | A port DoctorDirectory with specialtyOf(doctorId). The sample adapter holds D1 = Cardiology and D2 = Dermatology                                     |
| Rationale          | The receptionist must not type the specialty, because a wrong entry would match a wrong approval. The patient registry knows patients only           |
| Alternatives       | Specialty as a field of the booking request (can be typed wrongly) · doctor ID in the approval record (CR-01 asks for the specialty)                 |
| Current limitation | One specialty per doctor (A-9). A doctor who is not in the list cannot receive referral patients: the answer is “no valid approval”, with the reason |
| Revisit trigger    | The hospital offers a doctor registry                                                                                                                |

| **DN-05**          | **Refuse the whole register when one line is broken**                                                                            |
|--------------------|----------------------------------------------------------------------------------------------------------------------------------|
| Choice             | One broken line makes the register “not readable”. No record from that file is used                                              |
| Rationale          | A broken line may be the line that revokes an approval. If we skipped it, we could accept a patient whose approval was withdrawn |
| Current limitation | One typing mistake stops all referral bookings until the file is repaired. The message names the line, so the repair is quick    |
| Revisit trigger    | More than one broken file in a month                                                                                             |

![Figure 3.9](images/figure-3-9.png)

*Figure 3.9. Object diagram: one request and the register records of P6. Only AP-101 passes every condition. The red value is the reason each other record fails.*

![Figure 3.10](images/figure-3-10.png)

*Figure 3.10. Timing diagram of the two independent time rules for AP-101. R-19 looks at the consultation date. R-20 looks at the clock when the receptionist presses Book.*

## 3.8 Further views of the change

The figures below add no class and no rule. Together with the other figures they cover all fourteen UML diagram types (Appendix C).

![Figure 3.11](images/figure-3-11.png)

*Figure 3.11. Composite structure diagram: the inside of the gate. One incoming port, three outgoing ports, no stored state. The gate offers two operations, and the coordinator calls them at different points of book(request): isOpenFor(tier) asks ReferralFlag (check 4 of Figure 3.6), and check(...) asks DoctorDirectory and ApprovalRegister (check 6). The tier policy (check 5) runs between them, so a patient over the referral limits is refused before the register is read.*

![Figure 3.12](images/figure-3-12.png)

*Figure 3.12. State machine of an approval record as the gate sees it at one moment. The register file never changes state by itself; the clock and the Referral Office do.*

![Figure 3.13](images/figure-3-13.png)

*Figure 3.13. Profile diagram. The stereotypes this report adds to the ones from Milestones 2 and 3.*

## 3.9 Unit-level AAA tests for CR-01

Common Arrange: clock 2026-12-14 08:00, a FakeApprovalRegister with AP-101, a StubReferralFlag that is on, D1 in Cardiology, a RecordingSender and an empty store. “Refused” always means: store unchanged, 0 messages, no ID used.

| **ID** | **Arrange**                                  | **Act**                                                            | **Assert**                                                        |
|--------|----------------------------------------------|--------------------------------------------------------------------|-------------------------------------------------------------------|
| RP-01  | 0 active                                     | ReferralPatientPolicy.evaluate for a) 14 b) 15 c) 30 d) 31 minutes | a\) and d) REJECTED\_DURATION, b) and c) ALLOWED                  |
| RP-02  | 1 active                                     | evaluate for a) 30 b) 45 minutes                                   | REJECTED\_ACTIVE\_LIMIT for both (Q3 comes before Q4)             |
| RG-01  | Flag spy and register spy                    | isOpenFor(STANDARD), then check(P1, …)                             | true, NOT\_REQUIRED. Flag and register read 0 times               |
| RG-02  | Flag off                                     | isOpenFor(REFERRAL)                                                | false. Register read 0 times                                      |
| RG-03  | No record for P7                             | check(P7, D1, 15 Dec)                                              | NO\_VALID\_APPROVAL                                               |
| RG-04  | Only a Dermatology record                    | check(P6, D1, 15 Dec)                                              | NO\_VALID\_APPROVAL                                               |
| RG-05  | Clock 9 Dec                                  | Date 10 Dec, the first day                                         | APPROVED, AP-101                                                  |
| RG-06  | Clock 9 Dec                                  | Date 9 Dec, one day early                                          | NO\_VALID\_APPROVAL                                               |
| RG-07  | Common                                       | Date 20 Dec, the last day                                          | APPROVED                                                          |
| RG-08  | Common                                       | Date 21 Dec, one day late                                          | NO\_VALID\_APPROVAL                                               |
| RG-09  | Clock 18 Dec 16:59                           | Date 20 Dec                                                        | APPROVED, last usable minute                                      |
| RG-10  | Clock 18 Dec 17:00                           | Date 20 Dec                                                        | NO\_VALID\_APPROVAL, expired                                      |
| RG-11  | AP-101 is REVOKED                            | Date 15 Dec                                                        | NO\_VALID\_APPROVAL                                               |
| RG-12  | Register not readable                        | Date 15 Dec                                                        | REGISTER\_UNAVAILABLE, reason kept                                |
| RG-13  | D9 is not in the doctor list                 | check(P6, D9, 15 Dec)                                              | NO\_VALID\_APPROVAL, reason names D9. Register read 0 times       |
| RG-14  | Two records: first revoked, second valid     | Date 15 Dec                                                        | APPROVED with the ID of the second record                         |
| RB-01  | Common                                       | book(P6, D1, 09:00 to 09:30)                                       | CONFIRMED A1. One record, one message                             |
| RB-02  | Flag off                                     | book(P6, D1, 09:00 to 09:45)                                       | REJECTED\_REFERRAL\_DISABLED, not the duration (order 4 before 5) |
| RB-03  | P6 has 1 active appointment                  | book(P6, D2, 11:00 to 11:30)                                       | REJECTED\_ACTIVE\_LIMIT. Register read 0 times (order 5 before 6) |
| RB-04  | D1 is busy 09:00 to 09:30                    | book(P6, D1, 09:15 to 09:45)                                       | REJECTED\_DOCTOR\_UNAVAILABLE                                     |
| RB-05  | Register not readable                        | book(P1, D1, 09:00 to 09:30)                                       | CONFIRMED. Register read 0 times                                  |
| RB-06  | A1 of P6 stored, then the flag is set to off | cancel("A1")                                                       | DONE, status CANCELLED (R-23)                                     |
| RB-07  | Policy map without REFERRAL                  | Create the coordinator                                             | IllegalArgumentException, as in TC-20                             |

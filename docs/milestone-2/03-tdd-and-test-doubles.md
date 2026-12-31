# 4. Deliverable 2.3: Simulated TDD & Arrange–Act–Assert Test Suite Specification

Specification mapping: Deliverable 2.3 · Textbook Chapter 7

## 4.1 How we follow Red, Green, Refactor without code (§7.3)

“Red” means that a written check disagrees with the current design. We trace the check on the UML model and write down which assertion fails. “Green” is the smallest rule that makes the check pass. “Refactor” gives the rule a better place without changing any answer.

![Figure 4.1](images/figure-4-1.png)

*Figure 4.1. Activity diagram of the cycle we follow. In a design-only sprint, “run” means that two people trace the check on the UML model.*

The two episodes are simulated, as the deliverable asks. They are design traces, not a log of a running program. The numbers TC-01 to TC-20 refer to the test table in Section 4.4.

## 4.2 Episode 1: read-only availability query with adjacent dates

**Goal.** Answer “is D1 free?” for one slot, treat touching slots as free, and change nothing (US-02, R-6, R-8). **Starting point.** AvailabilityQuery.check exists in the model and always answers AVAILABLE.

![Figure 4.2](images/figure-4-2.png)

*Figure 4.2. Episode 1, step by step. Two short cycles lead to the \[start, end) rule, then the rule moves to its owner.*

| **Stage** | **Failing or passing check**                                                 | **Rule in the design**                                                                    | **Result**                                            |
|-----------|------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------|-------------------------------------------------------|
| Red 1     | TC-02: S1 is 09:00 to 09:30, ask for 09:15 to 09:45. Expected UNAVAILABLE    | Always AVAILABLE                                                                          | The result assertion fails. The state assertions pass |
| Green 1   | TC-02                                                                        | Any appointment of this doctor on that day means UNAVAILABLE                              | TC-01, TC-02 and TC-05 pass                           |
| Red 2     | TC-03: ask for 09:30 to 10:00, then 08:30 to 09:00. Expected AVAILABLE twice | The rule from Green 1                                                                     | The result assertion fails: the rule is too strict    |
| Green 2   | TC-03, and TC-04 one minute further                                          | Two slots overlap only if each one starts before the other one ends                       | TC-01 to TC-05 pass                                   |
| Refactor  | All earlier checks again                                                     | The rule moves to TimeSlot.overlaps. AvailabilityQuery and BookingCoordinator both use it | No answer changes. TC-08 passes with the same rule    |

The period check (TC-06) is a separate, small cycle of the same kind. We do not claim a full trace for it.

![Figure 4.3](images/figure-4-3.png)

*Figure 4.3. Timing diagram for Episode 1. Doctor D1 has S1 from 09:00 to 09:30. One minute separates “available” from “unavailable”.*

**What we learned.** The first green rule was wrong but useful. It passed three checks, so only the adjacent case showed that the rule was too strict. The refactoring is justified because an enquiry and a booking must mean the same thing by “overlap”.

## 4.3 Episode 2: refusing a past start with the injected clock

**Goal.** Refuse a booking that starts before the clinic clock’s now() (US-01, R-9). **Starting point.** BookingCoordinator before R-9 is added: it stores and notifies, but it has no time rule. A check that used the real time would give a different answer tomorrow, so the check needs a fixed ClinicClock first.

![Figure 4.4](images/figure-4-4.png)

*Figure 4.4. Episode 2, step by step. The injected clock makes a check about “now” give the same answer on every day.*

| **Stage** | **Failing or passing check**                                                                                                  | **Rule in the design**                                                        | **Result**                                                                                |
|-----------|-------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------|
| Red       | TC-14 a: the clock says 10:00 on 2026-12-15, book 09:59 to 10:29. Expected REJECTED\_PAST\_DATE, nothing stored, nothing sent | No time rule                                                                  | Three assertions fail: the result is CONFIRMED, one record is stored, one message is sent |
| Green     | TC-14 a                                                                                                                       | After the period check, a start earlier than now() gives REJECTED\_PAST\_DATE | TC-14 a passes                                                                            |
| Refactor  | TC-14 b (10:00) and c (10:01), and TC-07 to TC-13 again                                                                       | now() is read once per request. The check is named and always comes second    | All pass. 10:00 itself is allowed, because it is not earlier than now()                   |

![Figure 4.5](images/figure-4-5.png)

*Figure 4.5. Sequence diagram for TC-14 a. The coordinator stops at check 2, so it never reaches the store or the notifier.*

**What we learned.** The clock belongs behind an interface because of the test, not because of a second real clock. The order of the checks also became visible: an invalid period is refused before the clock is read (TC-16).

## 4.4 AAA test suite specification (§7.1 to 7.4)

### 4.4.1 Common setup and one test in full

- **Clock:** fixed at 2026-12-14 08:00, unless the test says otherwise.
- **Store:** a new, empty in-memory store for every test. Appointments that must exist before the test are added directly and named S1, S2 and so on. They use no A-number and cause no message.
- **Notifier:** a new spy with an empty message list. **Policies:** the two real classes.
- **State rule:** “unchanged” means that store.all() equals the copy taken before Act, in content and not only in size.
- **S1** always means: P1 with D1 on 2026-12-15, 09:00 to 09:30. Tests with parts a, b and c use a fresh setup for each part.

![Figure 4.6](images/figure-4-6.png)

*Figure 4.6. One test in full: TC-08. The state after Act is compared with the snapshot taken before it.*

### 4.4.2 Test table

All requests are for 2026-12-15 unless a date is given.

<table>
<colgroup>
<col style="width: 8%" />
<col style="width: 23%" />
<col style="width: 25%" />
<col style="width: 21%" />
<col style="width: 21%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Test</strong></th>
<th><strong>Arrange</strong></th>
<th><strong>Act (one call)</strong></th>
<th><strong>Assert: result</strong></th>
<th><strong>Assert: state and messages</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><strong>US-02</strong></td>
<td colspan="4"><strong>Availability query</strong></td>
</tr>
<tr class="even">
<td>TC-01</td>
<td>Empty store</td>
<td>check(D1, 09:00, 09:30)</td>
<td>AVAILABLE</td>
<td>Unchanged, still empty</td>
</tr>
<tr class="odd">
<td>TC-02</td>
<td>S1</td>
<td>check(D1, 09:15, 09:45)</td>
<td>UNAVAILABLE</td>
<td>Unchanged</td>
</tr>
<tr class="even">
<td>TC-03</td>
<td>S1</td>
<td>a) check(D1, 09:30, 10:00)<br />
b) check(D1, 08:30, 09:00)</td>
<td>AVAILABLE for both</td>
<td>Unchanged</td>
</tr>
<tr class="odd">
<td>TC-04</td>
<td>S1</td>
<td>a) check(D1, 09:29, 09:59)<br />
b) check(D1, 08:31, 09:01)</td>
<td>UNAVAILABLE for both</td>
<td>Unchanged</td>
</tr>
<tr class="even">
<td>TC-05</td>
<td>S1</td>
<td>check(D2, 09:00, 09:30)</td>
<td>AVAILABLE</td>
<td>Unchanged</td>
</tr>
<tr class="odd">
<td>TC-06</td>
<td>S1</td>
<td>a) check(D1, 10:00, 10:00)<br />
b) check(D1, 10:30, 10:00)<br />
c) check(D1, 23:45, 00:15 next day)</td>
<td>INVALID_PERIOD for all, no exception</td>
<td>Unchanged</td>
</tr>
<tr class="even">
<td><strong>US-01</strong></td>
<td colspan="4"><strong>Booking</strong></td>
</tr>
<tr class="odd">
<td>TC-07</td>
<td>Empty store</td>
<td>book(P1, D1, 09:00, 09:30)</td>
<td>CONFIRMED, ID A1</td>
<td>A1 stored. Exactly one message: A1, P1, D1, 2026-12-15, 09:00, 09:30</td>
</tr>
<tr class="even">
<td>TC-08</td>
<td>S1</td>
<td>book(P2, D1, 09:15, 09:45)</td>
<td>REJECTED_DOCTOR_UNAVAILABLE</td>
<td>Unchanged. No message</td>
</tr>
<tr class="odd">
<td>TC-09</td>
<td>S1</td>
<td>a) book(P2, D1, 09:30, 10:00)<br />
b) book(P2, D2, 09:00, 09:30)</td>
<td>CONFIRMED, ID A1</td>
<td>S1 and A1 stored. One message</td>
</tr>
<tr class="even">
<td>TC-10</td>
<td>Empty store</td>
<td>book(P1, D1, 09:00, end) with a length of a) 14 b) 15 c) 30 d) 31 minutes</td>
<td>a) and d) REJECTED_DURATION,<br />
b) and c) CONFIRMED</td>
<td>a) and d) empty, no message.<br />
b) and c) one record, one message</td>
</tr>
<tr class="odd">
<td>TC-11</td>
<td>Empty store</td>
<td>book(P2, D1, 09:00, end) with a length of a) 14 b) 15 c) 60 d) 61 minutes</td>
<td>a) and d) REJECTED_DURATION,<br />
b) and c) CONFIRMED</td>
<td>As TC-10</td>
</tr>
<tr class="even">
<td>TC-12</td>
<td>P1 has a) 1 b) 2 appointments with D2, from 11:00</td>
<td>book(P1, D1, 09:00, 09:30)</td>
<td>a) CONFIRMED<br />
b) REJECTED_ACTIVE_LIMIT</td>
<td>a) one added, one message<br />
b) unchanged, no message</td>
</tr>
<tr class="odd">
<td>TC-13</td>
<td>P2 has a) 3 b) 4 appointments with D2, from 11:00</td>
<td>book(P2, D1, 09:00, 09:30)</td>
<td>a) CONFIRMED<br />
b) REJECTED_ACTIVE_LIMIT</td>
<td>As TC-12</td>
</tr>
<tr class="even">
<td>TC-14</td>
<td>Clock fixed at 2026-12-15 10:00. Empty store</td>
<td>book(P1, D1) for a) 09:59 to 10:29 b) 10:00 to 10:30 c) 10:01 to 10:31</td>
<td>a) REJECTED_PAST_DATE<br />
b) and c) CONFIRMED</td>
<td>a) empty, no message<br />
b) and c) one record, one message</td>
</tr>
<tr class="odd">
<td>TC-15</td>
<td>S1, and S2: P1 with D2, 11:00 to 11:30. Clock at a) the default b) 2026-12-15 10:00</td>
<td>book(P1, D1, 09:00, 09:45). It breaks the limit, the length and the overlap rule</td>
<td>a) REJECTED_ACTIVE_LIMIT<br />
b) REJECTED_PAST_DATE</td>
<td>Unchanged. No message. The first failing check wins</td>
</tr>
<tr class="even">
<td>TC-16</td>
<td>Empty store. A clock that fails if it is read</td>
<td>a) book(P1, D1, 10:00, 10:00)<br />
b) book(P1, D1, 10:30, 10:00)<br />
c) book(P1, D1, 23:45, 00:15 next day)</td>
<td>INVALID_PERIOD for all three</td>
<td>Empty, no message, clock never read</td>
</tr>
<tr class="odd">
<td>TC-17</td>
<td>Empty store. A notifier that always throws NotificationException</td>
<td>book(P1, D1, 09:00, 09:30)</td>
<td>CONFIRMED_NOTIFICATION_FAILED, ID A1, isConfirmed() is true</td>
<td>A1 stays stored. Exactly one attempt</td>
</tr>
<tr class="even">
<td>TC-18</td>
<td>The state after TC-17</td>
<td>book(P1, D1, 09:00, 09:30) again</td>
<td>REJECTED_DOCTOR_UNAVAILABLE</td>
<td>Only A1 stored. Still one attempt in total</td>
</tr>
<tr class="odd">
<td>TC-19</td>
<td>S1. One refused booking (as TC-08) and one enquiry were made before</td>
<td>book(P2, D1, 09:30, 10:00)</td>
<td>CONFIRMED, ID A1</td>
<td>The refusal and the enquiry used no ID. One message in total</td>
</tr>
<tr class="even">
<td><strong>Wiring</strong></td>
<td colspan="4"><strong>Start-up</strong></td>
</tr>
<tr class="odd">
<td>TC-20</td>
<td>A policy map without PRIORITY_CHRONIC</td>
<td>Create a BookingCoordinator</td>
<td>IllegalArgumentException</td>
<td>No coordinator exists, so no request can arrive</td>
</tr>
</tbody>
</table>

AQ-01 to AQ-05 of Milestone 1 are TC-01, TC-02, TC-03, TC-05 and TC-06. The regression check of Milestone 1 became TC-19.

### 4.4.3 Which mistake would each test find?

A test is useful when a likely mistake makes it fail. The table lists small mistakes (mutations) and the tests that catch them.

| **Mistake in the design**                                 | **Tests that must fail**  |
|-----------------------------------------------------------|---------------------------|
| Touching slots count as an overlap (\<= instead of \<)    | TC-03, TC-09 a, TC-19     |
| An overlap of one minute is ignored                       | TC-04                     |
| The doctor is ignored in the overlap search               | TC-05, TC-09 b            |
| A slot of zero minutes is accepted                        | TC-06 a, TC-16 a          |
| A booking that crosses midnight is accepted (R-2)        | TC-06 c, TC-16 c          |
| The limit is checked with \> instead of \>=               | TC-12 b, TC-13 b, TC-15 a |
| 15 minutes is refused                                     | TC-10 b, TC-11 b          |
| The duration is checked before the limit                  | TC-15 a                   |
| A start equal to now() is refused                         | TC-14 b                   |
| The clock is read before the period check                 | TC-16                     |
| A refused booking still sends a message                   | TC-08, TC-19              |
| A failed message is sent again, or the booking is removed | TC-17, TC-18              |
| A refused booking uses up an ID                           | TC-19                     |

Figure 4.7 shows the same tests on the booking process. Every branch has at least one test.

![Figure 4.7](images/figure-4-7.png)

*Figure 4.7. Activity diagram for book(request). The tests that cover each branch are shown in blue.*

### 4.4.4 Desk-check record

The Milestone 1 plan asks that both members trace the tests on the model. That record must come from the team.

| **Part**       | **Traced by**                              | **Checked by**                             | **Date and findings**                      |
|----------------|--------------------------------------------|--------------------------------------------|--------------------------------------------|
| TC-01 to TC-06 | **Traced by Laven, checked by Zhin, 30 Dec 2026, one finding: TC-16 c added** |
| TC-07 to TC-20 | **Traced by Laven, checked by Zhin, 31 Dec 2026, one finding: TC-16 c added** |

## 4.5 Test doubles specification (§7.5)

The coordinator is the subject under test, so it is always real. Only its three boundaries are replaced.

![Figure 4.8](images/figure-4-8.png)

*Figure 4.8. Class diagram of the test wiring. The coordinator and the policies are real. Orange classes are test doubles and exist only in tests.*

| **Kind**     | **Double**               | **Behaviour**                                                                                     | **Used in**                                                          |
|--------------|--------------------------|---------------------------------------------------------------------------------------------------|----------------------------------------------------------------------|
| Stub         | FixedClinicClock         | now() always returns the date and time given in Arrange                                           | All booking tests except TC-16. TC-14 and TC-15 b set a special time |
| Dummy        | UnreadableClock          | It only fills the constructor. The test fails if anybody reads it                                 | TC-16                                                                |
| Fake         | InMemoryAppointmentStore | A working store that keeps a list. In Sprint 1 it is the same class as the adapter                | TC-01 to TC-19                                                       |
| Spy          | RecordingSender          | It keeps every message in a list. The test reads the list after Act                               | TC-07 to TC-16 and TC-19                                             |
| Mock         | Expecting sender         | An alternative to the spy. The expectation is set before Act: “once with this message” or “never” | TC-07 and TC-08, if the team chooses to use a mock tool              |
| Fault double | FailingSender            | It counts the attempt and then throws the declared NotificationException                          | TC-17 and TC-18                                                      |

**What the notification tests must show:**

- **(a) A confirmed booking sends the exact message once (TC-07).** The spy’s list has exactly one entry, and all six values are equal to the expected ones.
- **(b) A refused booking sends nothing (TC-08, TC-10 a and d, TC-12 b, TC-14 a, TC-15, TC-16).** The spy’s list is empty.
- **(c) A failed message does not undo the booking (TC-17).** The outcome says that the message failed, A1 is stored, and the double counted one attempt.

**Limits of the doubles.** The spy does not prove that a message reaches a patient, and the fixed clock does not prove that the computer’s clock is right. Those questions belong to later integration checks.

**Contract test for every BookingPolicy.** The same four checks run for StandardPatientPolicy, PriorityChronicPatientPolicy and every future policy.

| **Check** | **What is checked**                                                                                                      | **Contract part** |
|-----------|--------------------------------------------------------------------------------------------------------------------------|-------------------|
| CT-1      | For 0 to 10 active appointments and 1 to 120 minutes, a decision is returned. It is never null and there is no exception | Q1, Q2            |
| CT-2      | At or above the active limit, the answer is REJECTED\_ACTIVE\_LIMIT, even if the length is also wrong                    | Q3                |
| CT-3      | Below the limit, the lengths 14, 15, maxMinutes and maxMinutes + 1 give refused, allowed, allowed, refused               | Q4, Q5            |
| CT-4      | The same facts, given twice, get the same decision                                                                       | I3                |

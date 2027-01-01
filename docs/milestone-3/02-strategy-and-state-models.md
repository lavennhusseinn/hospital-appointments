# 3. Behavioural Patterns: Strategy and State Lifecycle

*Specification mapping: Deliverable 3.2 · Textbook Chapter 9 (Sections 9.1 to 9.5 and 9.7)*

## 3.1 Variation pressure analysis: Strategy versus State (§9.1 to 9.3, 9.7)

Both patterns replace an if / else cascade with one class per case, so they look alike in a class diagram. They answer different questions. **Strategy** answers "which rule applies to **this kind of patient**?" **State** answers "what may happen to **this appointment now**?"

| **Question**                                     | **Tier policy → Strategy**                              | **Appointment lifecycle → State**                                                    |
|--------------------------------------------------|---------------------------------------------------------|--------------------------------------------------------------------------------------|
| What varies?                                     | The algorithm (limits) by patient tier                  | The allowed operations by the stage of one appointment                               |
| Who chooses the variant?                         | The coordinator, once per request: policies.get(tier)   | The appointment itself: its current state object decides, and returns the next state |
| Does the choice change over time for one object? | No. P1 is Standard for the whole request                | Yes. A1 goes from Confirmed to Checked in to Completed                               |
| Memory between calls?                            | None. Policies are pure (Milestone 2, invariant I3)     | Yes. The state is the memory                                                         |
| What would the cascade look like?                | if (tier.equals("Standard")) … (starter smell S4, SM-5) | if (status == CONFIRMED && op == CANCEL && now \< start) … in every operation        |
| Change pressure                                  | CP-1: a new tier (Staff, Dialysis)                      | CP-8 (new): a new stage (for example Rescheduled) or a new time window               |
| Wrong choice would cause                         | A policy that stores the last patient (breaks I3)       | Tier rules mixed into each state, multiplied by 5 states                             |

![Figure 3.1](images/figure-3-1.png)

*Figure 3.1. Strategy (top) and State (bottom) side by side. The structure is similar; who chooses and when the choice changes are different.*

![Figure 3.2](images/figure-3-2.png)

*Figure 3.2. The Strategy from Milestone 2, unchanged except that the tier now comes from PatientDirectory (R-11).*

## 3.2 The State model of an appointment (§9.3)

Milestone 1 (Figure 3.14) had only one designed state, Active, and drew the rest dashed. Sprint 2 designs the full lifecycle with **five states**. Active from Milestone 1 is now split into **Confirmed** (booked, patient not yet here) and **Checked in** (patient at the clinic).

| **State**  | **Meaning**                                                | **Active? (R-13)** | **Final?** |
|------------|------------------------------------------------------------|--------------------|------------|
| CONFIRMED  | Created by a successful book(...). The patient is expected | Yes                | No         |
| CHECKED_IN | The patient arrived and the receptionist checked them in   | Yes                | No         |
| COMPLETED  | The consultation was held                                  | No                 | Yes        |
| CANCELLED  | Cancelled before the start, on the patient's request (A-8) | No                 | Yes        |
| NO_SHOW    | The slot ended and the patient never checked in            | No                 | Yes        |

**Design.** Appointment is the context. It keeps a private AppointmentState field and delegates each of the four operations to it. Each state returns a TransitionResult that says DONE with the next state, or gives a rejection. Only the appointment changes its own field, and only when the result is DONE. There is **no setter** for the state, the status or the slot.

The three final states behave the same way: they reject every operation. They share an abstract TerminalState, which is a deliberate exception to the "no base class" choice in Milestone 2, Section 2.4. There it was rejected because subclasses could override half a rule; here the subclasses override nothing and only name their status, so LSP holds.

![Figure 3.3](images/figure-3-3.png)

*Figure 3.3. Class diagram of the State context and the state implementations. Yellow types are new in Sprint 2.*

![Figure 3.4](images/figure-3-4.png)

*Figure 3.4. State machine diagram of an appointment, with the guards from R-14 to R-16.*

## 3.3 Complete State Transition Table

Every current state is crossed with every operation: 5 × 4 = 20 rows, plus creation and the service-level "not found" case. Times use appointment A1, D1, 2026-12-15, slot \[09:00, 09:30).

| **\#** | **Current state** | **Operation**   | **Guard**            | **Result state or rejection**                 | **Side effect**            | **Test**     |
|--------|-------------------|-----------------|----------------------|-----------------------------------------------|----------------------------|--------------|
| 0      | (none)            | book(...)       | all 5 checks pass    | CONFIRMED                                     | stored, one confirmation   | TC-07        |
| 1      | CONFIRMED         | checkIn(now)    | 08:30 ≤ now \< 09:30 | CHECKED_IN                                    | save                       | ST-04, ST-23 |
| 2      | CONFIRMED         | checkIn(now)    | now \< 08:30         | REJECTED_TOO_EARLY · stays CONFIRMED          | none                       | ST-05        |
| 3      | CONFIRMED         | checkIn(now)    | now ≥ 09:30          | REJECTED_TOO_LATE · stays CONFIRMED           | none                       | ST-06        |
| 4      | CONFIRMED         | complete(now)   | any                  | REJECTED_ILLEGAL_TRANSITION · stays CONFIRMED | none                       | ST-08        |
| 5      | CONFIRMED         | cancel(now)     | now \< 09:00         | CANCELLED                                     | slot and count freed; save | ST-01, ST-03 |
| 6      | CONFIRMED         | cancel(now)     | now ≥ 09:00          | REJECTED_TOO_LATE · stays CONFIRMED           | none                       | ST-02        |
| 7      | CONFIRMED         | markNoShow(now) | now ≥ 09:30          | NO_SHOW                                       | count freed; save          | ST-10        |
| 8      | CONFIRMED         | markNoShow(now) | now \< 09:30         | REJECTED_TOO_EARLY · stays CONFIRMED          | none                       | ST-11        |
| 9      | CHECKED_IN        | checkIn(now)    | any                  | REJECTED_ILLEGAL_TRANSITION                   | none                       | ST-21        |
| 10     | CHECKED_IN        | complete(now)   | any                  | COMPLETED                                     | count freed; save          | ST-07        |
| 11     | CHECKED_IN        | cancel(now)     | any                  | REJECTED_ILLEGAL_TRANSITION (patient is here) | none                       | ST-09        |
| 12     | CHECKED_IN        | markNoShow(now) | any                  | REJECTED_ILLEGAL_TRANSITION                   | none                       | ST-22        |
| 13–16  | COMPLETED         | each of the 4   | any                  | REJECTED_ALREADY_CLOSED                       | none                       | ST-12        |
| 17–20  | CANCELLED         | each of the 4   | any                  | REJECTED_ALREADY_CLOSED                       | none                       | ST-13, ST-15 |
| 21–24  | NO_SHOW           | each of the 4   | any                  | REJECTED_ALREADY_CLOSED                       | none                       | ST-14        |
| 25     | (unknown ID)      | any             | findById is empty    | REJECTED_NOT_FOUND                            | none                       | ST-18        |

| **Confirmation required by §9.3**                        | **How the design guarantees it**                                                                                                                                                        |
|----------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| No unrestricted public setStatus(...) exists             | Appointment has no setter. The state field is private and is assigned in one line only, after a DONE result. AppointmentStatus is read-only through status(). Checked in review (ST-19) |
| Every rejected action leaves the current state unchanged | A rejection carries no next state, so there is nothing to assign. The lifecycle service does not call save() on a rejection (ST-20)                                                     |
| Terminal states reject further transitions               | COMPLETED, CANCELLED and NO_SHOW extend TerminalState, which answers REJECTED_ALREADY_CLOSED to all four operations (rows 13 to 24)                                                     |

![Figure 3.5](images/figure-3-5.png)

*Figure 3.5. Timing diagram of the time guards for A1 (09:00 to 09:30). The dashed lines are the exact boundaries tested by ST-02 to ST-06, ST-10 and ST-11.*

## 3.4 Who calls the lifecycle

A new application service, **AppointmentLifecycleService**, offers cancel(id), checkIn(id), complete(id) and markNoShow(id). It loads the appointment, reads the clinic clock once, asks the appointment, and saves only after DONE. The rules live in the states, not in the service.

![Figure 3.6](images/figure-3-6.png)

*Figure 3.6. Activity diagram of one lifecycle operation in AppointmentLifecycleService.*

![Figure 3.7](images/figure-3-7.png)

*Figure 3.7. Sequence diagram: cancelling A1 at 08:40. The state object decides; the appointment applies the result; the service saves.*

![Figure 3.8](images/figure-3-8.png)

*Figure 3.8. Sequence diagram of an illegal jump: complete(A1) while A1 is only Confirmed. The state stays the same and nothing is saved.*

**Effect on booking.** Because only active appointments count (R-13), cancelling A1 frees both P1's active count and D1's slot. This is how the lifecycle meets R-4 and R-6 without any new code in the coordinator: countActiveFor and forDoctor return active appointments only (Section 4.6).

## 3.5 AAA test specifications for the State pattern

Common Arrange: appointment A1 for P1 (Standard) with D1, slot \[09:00, 09:30) on 2026-12-15, state CONFIRMED, stored in a fake InMemoryAppointmentStore; a FixedClinicClock set per test; a spy that counts calls to save.

| **ID** | **Arrange (beyond the common setup)**         | **Act**                                      | **Assert**                                                            |
|--------|-----------------------------------------------|----------------------------------------------|-----------------------------------------------------------------------|
| ST-01  | clock 08:40; P1 has 1 active                  | cancel("A1")                                 | DONE; status CANCELLED; P1 active count 0; save called once           |
| ST-02  | clock 09:00 (exactly the start)               | cancel("A1")                                 | REJECTED_TOO_LATE; status CONFIRMED; save 0 times                     |
| ST-03  | clock 08:59                                   | cancel("A1")                                 | DONE (last allowed minute)                                            |
| ST-04  | clock 08:30                                   | checkIn("A1")                                | DONE; status CHECKED_IN                                               |
| ST-05  | clock 08:29                                   | checkIn("A1")                                | REJECTED_TOO_EARLY; status CONFIRMED                                  |
| ST-06  | clock 09:30 (exactly the end)                 | checkIn("A1")                                | REJECTED_TOO_LATE; status CONFIRMED                                   |
| ST-07  | A1 CHECKED_IN; clock 09:25                    | complete("A1")                               | DONE; status COMPLETED; isActive() false                              |
| ST-08  | A1 CONFIRMED; clock 09:10                     | complete("A1")                               | REJECTED_ILLEGAL_TRANSITION; status CONFIRMED; save 0 times           |
| ST-09  | A1 CHECKED_IN                                 | cancel("A1")                                 | REJECTED_ILLEGAL_TRANSITION; status CHECKED_IN                        |
| ST-10  | clock 09:30                                   | markNoShow("A1")                             | DONE; status NO_SHOW                                                  |
| ST-11  | clock 09:29                                   | markNoShow("A1")                             | REJECTED_TOO_EARLY; status CONFIRMED                                  |
| ST-12  | A1 COMPLETED                                  | cancel("A1")                                 | REJECTED_ALREADY_CLOSED; status COMPLETED                             |
| ST-13  | A1 CANCELLED                                  | checkIn("A1")                                | REJECTED_ALREADY_CLOSED; status CANCELLED                             |
| ST-14  | A1 NO_SHOW                                    | complete("A1")                               | REJECTED_ALREADY_CLOSED; status NO_SHOW                               |
| ST-15  | clock 08:40                                   | cancel("A1") twice                           | first DONE; second REJECTED_ALREADY_CLOSED; save called once in total |
| ST-16  | P1 has A1 and A3 active (2 of 2); clock 08:40 | cancel("A1"), then book(P1, D2, 10:00–10:30) | booking CONFIRMED (R-13 frees the count for R-4)                      |
| ST-17  | clock 08:40                                   | cancel("A1"), then book(P2, D1, 09:00–09:30) | booking CONFIRMED (R-13 frees the slot for R-6)                       |
| ST-18  | empty store                                   | cancel("A9")                                 | REJECTED_NOT_FOUND; store unchanged                                   |
| ST-19  | design review of Appointment                  | list public operations                       | only status, isActive, slot, IDs and the 4 operations; no setter      |
| ST-20  | RecordingSender and save spy                  | every rejected case above                    | save 0 times; 0 messages                                              |
| ST-21  | A1 CHECKED_IN                                 | checkIn("A1")                                | REJECTED_ILLEGAL_TRANSITION                                           |
| ST-22  | A1 CHECKED_IN; clock 09:40                    | markNoShow("A1")                             | REJECTED_ILLEGAL_TRANSITION (a checked-in patient is never a no-show) |
| ST-23  | clock 09:29 (last minute before the end)       | checkIn("A1")                                | DONE; status CHECKED_IN (the window closes at 09:30, not earlier)     |

## 3.6 Observer and Command: working-knowledge evaluation (§9.4, 9.5)

### Observer: publish an event after a booking is stored

**Where it could fit.** After step 6 of book(...), the coordinator could publish AppointmentBooked to several listeners: the confirmation sender, the audit log and a future doctor-rota screen. New recipients would be added without editing the coordinator (OCP).

**The risk: partial failure.** Listeners run one after another. If the SMS listener succeeds and the audit listener throws, the patient has a message, the audit has nothing, and later listeners may never run. The appointment is already stored, so a rollback is wrong (Milestone 2, Section 3.4). Each listener would need its own failure policy, and the outcome type would have to say which listeners failed.

**Decision: not adopted in Sprint 2.** There is one recipient (the notifier, R-10) and one cross-cutting concern (auditing), which the Decorator already covers. Revisit when a second independent recipient is a real request.

![Figure 3.9](images/figure-3-9.png)

*Figure 3.9. A possible Observer design and its partial-failure problem. Not adopted.*

### Command: a request saved now and executed later

**Where it could fit.** A patient phones at 08:40 to cancel, but the receptionist is busy at the desk. The request could be saved as a CancelAppointmentCommand and executed later from a queue.

**The risk: a stale command.** At 08:40, A1 was Confirmed and before its start. At 09:05, A1 may be checked in or past its start. A command that kept its 08:40 check would cancel a patient who is in the waiting room. Validation must therefore run when the command **executes**, against the current state and the current clock. Our State design already does this, because the guard reads now when the operation runs.

**Decision: not adopted.** There is one receptionist and no queue. Revisit together with "several receptionists at once", which is out of scope.

![Figure 3.10](images/figure-3-10.png)

*Figure 3.10. A possible Command design and the stale-command problem. Not adopted.*

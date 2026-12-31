# 04 — Wireframes & Capacity-Aware Sprint 1 Task Breakdown

> SE506 · Milestone 1 · Deliverable 1.4 · Textbook Chapter 4.2 (wireframes & walkthrough), 4.3 (vertical slicing), 4.4 (iteration planning) · Appendix C.6

The views below are **proposed low-fidelity sketches**. They are not screenshots of screens that exist. They are deliberately toolkit-neutral: a thin console interaction can deliver them, and choosing a web framework now would add work without answering any domain question.

---

## 1. Low-Fidelity Wireframes

### View A — Submit a Booking Request (US-01)

```
+--------------------------------------------------------------+
|  UKH Hospital · Outpatient Booking            [Receptionist] |
+--------------------------------------------------------------+
|  Patient ID     [ P1            ]   Tier: Standard (shown)   |
|  Doctor ID      [ D1            ]   Dr. (sample) - General   |
|  Date           [ 2026-12-15    ]                            |
|  Start time     [ 09:00 ]                                    |
|  End time       [ 09:30 ]   (exclusive - slot ends BEFORE    |
|                              09:30; next may start 09:30)    |
|  Length         30 min      Allowed for Standard: 15-30 min  |
|                                                              |
|                 [ Book consultation ]   [ Clear ]            |
|--------------------------------------------------------------|
|  i  Demo mode: sample patients/doctors only; appointments    |
|     are kept for this session only.                          |
+--------------------------------------------------------------+
```

| Element | Example or behaviour |
|---|---|
| Patient ID | `P1` from the sample list. The tier is displayed, never typed (prevents the S4 "Standard" typo) |
| Doctor ID | `D1` from the sample list |
| Date / Start / End | `2026-12-15`, `09:00`, `09:30` |
| Period explanation | "Includes 09:00–09:29. Ends before 09:30." Makes the `[start, end)` rule visible |
| Length hint | Computed duration plus the tier's allowed range (R-3/R-4/R-5) |
| Action | **Book consultation** → `AppointmentCoordinator.book(...)` |
| Scope note | Controlled demo. Records last only for this session (DN-01) |

![Figure 5.1. Wireframe View A. Submit a booking request.](images/figure-5-1.png)

*Figure 5.1. Wireframe View A. Submit a booking request.*

### View B — Request Outcome: Confirmation / Rejection (US-01)

```
+--------------------------------------------------------------+
|  Booking outcome                                             |
+--------------------------------------------------------------+
|  [OK] CONFIRMED                                              |
|       Appointment A1                                         |
|       Patient P1 (Standard)  ·  Doctor D1                    |
|       2026-12-15  [09:00, 09:30)                             |
|       Patient now has 1 of 2 active appointments.            |
|                                                              |
|                  [ New booking ]   [ Check availability ]    |
+--------------------------------------------------------------+

+--------------------------------------------------------------+
|  Booking outcome                                             |
+--------------------------------------------------------------+
|  [X] REJECTED - Doctor unavailable                           |
|      D1 already has an appointment overlapping 09:15-09:45.  |
|      No appointment was created.                             |
|                                                              |
|                  [ Change time ]   [ Check availability ]    |
+--------------------------------------------------------------+
```

| `OutcomeType` | Information shown | State |
|---|---|---|
| `CONFIRMED` | Appointment ID, patient + tier, doctor, date, `[start, end)`, new active count | One appointment added |
| `REJECTED_DOCTOR_UNAVAILABLE` | "D1 already has an appointment overlapping …" | **No new appointment stored** |
| `REJECTED_ACTIVE_LIMIT` | "P1 (Standard) already has 2 of 2 active appointments." | **No new appointment stored** |
| `REJECTED_DURATION` | "Standard consultations must be 15–30 minutes. Requested: 45." | **No new appointment stored** |
| `INVALID_PERIOD` | "The end time must be after the start time, on the same day." | **No new appointment stored** |
| Malformed text (e.g. `9am`) | *Proposed:* the future console layer names the field to correct. The coordinator never sees it | Nothing reaches the domain |

> **Sketch vs. backlog check:** View B shows **separate** messages for the limit and duration failures. The starter printed one vague "Booking refused". This difference is new work, and `OutcomeType` in doc 02 is designed to support it. We record it rather than hiding it.

![Figure 5.2. Wireframe View B. The same view after a confirmed request and after a refused one.](images/figure-5-2.png)

*Figure 5.2. Wireframe View B. The same view after a confirmed request and after a refused one.*

### View C — Read-Only Availability Enquiry (US-02, Sprint 1 slice)

```
+--------------------------------------------------------------+
|  Is the doctor free?                       (read-only check) |
+--------------------------------------------------------------+
|  Doctor ID      [ D1            ]                            |
|  Date           [ 2026-12-15    ]                            |
|  Start time     [ 09:30 ]                                    |
|  End time       [ 10:00 ]  (exclusive)                       |
|                                                              |
|                 [ Check availability ]                       |
|--------------------------------------------------------------|
|  RESULT:  [OK] D1 is AVAILABLE 09:30-10:00                   |
|                                                              |
|  i  This check did NOT create or hold an appointment.        |
|     A booking made later may still be refused (e.g. the      |
|     patient's tier limit).            [ Book this slot -> ]  |
+--------------------------------------------------------------+
```

| Element | Example or behaviour |
|---|---|
| Doctor ID | `D1` from the sample list |
| Date / Start / End (exclusive) | `2026-12-15`, `09:30`, `10:00` |
| Action | **Check availability** → `checkAvailability(...)`. Never calls `book` |
| Result | `AVAILABLE` / `UNAVAILABLE` / `INVALID_PERIOD` (AQ-01…AQ-05) |
| Explanation | "This check did not create or hold an appointment" (R-8, A-6) |
| Book this slot → | Only *navigates* to View A with the fields pre-filled. The receptionist must still press **Book** |

![Figure 5.3. Wireframe View C. The read-only availability enquiry.](images/figure-5-3.png)

*Figure 5.3. Wireframe View C. The read-only availability enquiry.*

### Walkthrough of the sketches against stored state (§4.2)

| Step | View | Input | Shown | Stored appointments afterwards |
|---|---|---|---|---|
| 1 | A → B | P1, D1, [09:00, 09:30) | CONFIRMED A1 | {A1} |
| 2 | A → B | P2, D1, [09:15, 09:45) | REJECTED — doctor unavailable | {A1} *(unchanged)* |
| 3 | C | D1, [09:30, 10:00) | AVAILABLE | {A1} *(unchanged)* |
| 4 | A → B | P2, D1, [09:30, 10:00) | CONFIRMED **A2** | {A1, A2} |

Step 3 matters because it shows that an enquiry consumes nothing. Step 4 matters because the adjacent booking is accepted. If clinic staff expect a turnover gap at 09:30, that is a **candidate rule** (assumption A-5), not something to add silently.

---

## 2. Capacity-Aware Sprint 1 Plan (Template C.6)

<!-- Appendix C.6. Hours are the team's own estimates for Sprint 1. They are not official contact hours or measured productivity. -->

# Iteration plan: Team Zhin & Laven, Sprint 1 (Weeks 4–5)

## Iteration goal
Let the receptionist inspect whether one doctor is free for one time slot, and see an identifiable result for an invalid period, **without changing any stored appointment** (US-02). This is delivered as a design-level, simulated sprint. The optional Java implementation is **not selected**.

## Capacity

| Person | Role this sprint | Hours available |
|---|---|---:|
| Zhin | Modelling lead · Scrum facilitator | 9 |
| Laven | Acceptance / test-spec lead · Repository & CI lead | 9 |
| **Total available** | | **18** |

Reserved for coordination, integration and administration (stand-ups, board updates, Moodle submission, merge conflicts): **3 h ≈ 17 %** of 18 h.
**Net planning budget: 15 person-hours** (18 − 3).

## Forecast work

| # | Task (US-02 slice) | Category | Owner | Person-hours |
|---|---|---|---|---:|
| T1 | Finalise the query contract (`checkAvailability` signature, `AvailabilityResult`, DN-02 wording) and refresh AQ-01…AQ-05 | Contract / Examples Refinement | Laven | 2 |
| T2 | Update the UML class diagram and scenario trace for the enquiry path; confirm INV-9 ownership; align wireframe View C with the model | OO Modelling | Zhin | 3 |
| T3 | Write AAA test specifications for AQ-01…AQ-05 + the ID-regression check, including state-unchanged assertions, and desk-check them against the UML | AAA Test Specification | Laven | 2.5 |
| T4 | Extend the repository check gate to the Sprint 1 documents and confirm a hosted CI run | Enabling (EN-01) | Laven | 0.5 |
| T5 | Peer PR review: Zhin reviews Laven's PRs and Laven reviews Zhin's (1 h each), then corrections and re-checks | Peer PR Review | Zhin + Laven | 2 |
| T6 | Walkthrough rehearsal: vision → slice → UML → AQ examples → plan (one timed run-through, both present) | Walkthrough Rehearsal | Zhin + Laven | 2 |

**Selected work: 12 person-hours.**
**Unallocated uncertainty buffer: 3 person-hours** (15 − 12). This is room for risk, for example an unexpected policy question about unknown doctor IDs, or review findings that need a second round. It is **not** a promise to pull in US-03.

> Shared tasks count once per person: T5 and T6 are 1 h × 2 people = 2 person-hours each. Review and correction (T5) are inside the budget. Calling them "after development" would not make them free. **Not selected:** the optional Java implementation. It is optional in the specification, and the team chose a design-only delivery.

## Calendar and skill constraints
- Zhin has traced the starter monolith in the most detail, so we hold a **30-minute pairing session at the start of Week 4**. There Zhin walks Laven through the `TimeSlot`/coordinator model before T3 begins, so that the AAA specifications match the model.
- With two members, each review depends on the one other person. Each PR must be opened **by mid Week 5**, at least two days before submission, so that a blocking finding can still be fixed.
- The walkthrough rehearsal (T6) is booked for the last team meeting before the in-class walkthrough.

## When to replan
- If any task's estimate rises by **more than 2 hours**, the facilitator (Zhin) raises it at the next stand-up. The team first spends buffer hours. If the buffer is gone, it reduces polishing of wireframe Views A and B (US-01, not the Sprint 1 slice) before cutting T3 or T5 (AAA specifications and peer review are never cut to hit a date).
- If AQ examples, wireframe View C and the UML disagree, stop and settle the disagreement openly before continuing (§4.2).
- Decisions are made by both members at stand-up and recorded in the board card's comments.

- ## Sprint 1 risks

| ID | Risk | Likelihood | Impact | Response | Owner |
|---|---|---|---|---|---|
| RK-1 | With only two members, one person being ill or busy blocks every review | Medium | High | Open each pull request by mid Week 5, so a delayed review still leaves time to fix findings | Zhin |
| RK-2 | AAA specifications and the UML model drift apart while both are edited | Medium | Medium | Do the 30-minute pairing session before T3 starts, and re-run the desk-check after any model change | Laven |
| RK-3 | A new policy question (e.g. unknown doctor IDs) appears during the sprint | Low | Medium | Record it as an open question on the US-02 card and pay for it from the 3-hour buffer, not by cutting review. If the buffer is already spent, reduce polishing of wireframe Views A and B before cutting T3 or T5 | Laven |
| RK-4 | Wireframe View C, acceptance examples AQ-01…AQ-05 and the UML model disagree | Low | Medium | Stop and settle the difference before continuing, as the replan rules say | Zhin |

## 3. UI/UX Design Proposal

This section shows how Views A, B and C could look as a finished application. It is a proposal, not a screenshot of a working program. The scope has not changed: a web or mobile interface is still deferred ([01 — Vision & Scope](01-vision-and-scope.md), Section 2), and Sprint 1 still delivers the design of US-02 with a thin console view. The design uses the same fields, rules and messages as the wireframes, so the domain model does not need to change for it.

### 3.1 What similar systems do

We looked at the public documentation of four systems that handle appointments (read on 31 December 2026) and compared one idea from each with our design.

| System | What its documentation shows | What it means for our design |
|---|---|---|
| [Bahmni](https://bahmni.atlassian.net/wiki/x/M4A8C), hospital system | Staff choose patient, service, date, time and provider. An overlapping booking for the same patient gives a warning, and staff may ignore it. Statuses are Scheduled, Checked-in, Completed, Missed and Cancelled | A doctor overlap is refused in our system, not only warned about (R-6). Overlap for one patient is still our open question A-4, and a warning is one possible answer. The statuses support the later states in Figure 3.14 |
| [OpenMRS](https://openmrs.atlassian.net/wiki/spaces/docs/pages/25475777/Appointment+Scheduling+Module), medical record system | Separate screens for provider schedules, managing appointments and daily appointments | The day schedule is a separate screen. It stays deferred, because it needs doctor working hours (A-3) |
| [NHS App](https://www.nhs.uk/nhs-app/help/appointments/book-gp-appointment/), patient app | The path is Appointments, Book an appointment, Check for available appointments | Checking comes before booking. Our first screen is the availability check (US-02) |
| [Zocdoc](https://www.zocdoc.com/about/how-it-works/), patient booking site | Patients see real-time availability, book at once, then get an email and reminders | The outcome appears at once with its details. Reminders stay deferred ([01 — Vision & Scope](01-vision-and-scope.md), Section 2) |

### 3.2 Screen flow

![Figure 5.4. Screen flow. Solid screens use the current design. Dashed screens wait for US-03 and US-04.](images/figure-5-4.png)

*Figure 5.4. Screen flow. Solid screens use the current design. Dashed screens wait for US-03 and US-04.*

### 3.3 Screens for the current stories (US-01, US-02)

![Figure 5.5. Availability check (View C, US-02). The result says that nothing was booked or held.](images/screen-1.png)

*Figure 5.5. Availability check (View C, US-02). The result says that nothing was booked or held.*

![Figure 5.6. Booking form (View A, US-01). The tier, the active count and the allowed length are shown, never typed.](images/screen-2.png)

*Figure 5.6. Booking form (View A, US-01). The tier, the active count and the allowed length are shown, never typed.*

![Figure 5.7. Outcome messages (View B). There is one message for each OutcomeType, plus a field message for badly typed input.](images/screen-3.png)

*Figure 5.7. Outcome messages (View B). There is one message for each OutcomeType, plus a field message for badly typed input.*

![Figure 5.8. The same three steps on a phone or small tablet, still used by the receptionist.](images/screen-6.png)

*Figure 5.8. The same three steps on a phone or small tablet, still used by the receptionist.*

### 3.4 Screens for later stories

These two screens are ideas for the backlog. They are not part of Sprint 1. Appointments A3 and A4 are constructed examples.

![Figure 5.9. Day schedule (deferred calendar view). It needs doctor working hours first (A-3).](images/screen-4.png)

*Figure 5.9. Day schedule (deferred calendar view). It needs doctor working hours first (A-3).*

![Figure 5.10. A patient's active appointments (US-03) and cancelling one (US-04). Cancelling asks for confirmation and says what will change.](images/screen-5.png)

*Figure 5.10. A patient's active appointments (US-03) and cancelling one (US-04). Cancelling asks for confirmation and says what will change.*

### 3.5 Design choices and the rules behind them

| Choice | Reason |
|---|---|
| Check and book are two separate screens | A check must never look like a booking (R-8, INV-9) |
| "Book this slot" only fills in the form | AVAILABLE is a snapshot, not a hold (A-6). The receptionist must still press Book consultation |
| The end time is explained next to the field | [start, end) is easy to misread. The text says when the next patient can start (C-2) |
| Patient and doctor are chosen from a list | Only P1 to P4 and D1 to D3 exist (A-2). A list also prevents typing mistakes |
| Every refusal gives one reason and a next step | The first failing check is shown ([02 — Initial Domain Model](02-initial-domain-model.md), Section 4.3), and the entries stay in the form |
| Period and typing errors appear at the field | The receptionist sees what to correct. Badly typed text never reaches the coordinator (DN-02) |
| Results use a symbol and words as well as colour | The result is still clear to someone who cannot tell red from green |
| Text contrast is at least 4.5 to 1 | Body text, buttons and messages were checked against this common accessibility minimum (WCAG level AA) |

If a web interface is ever selected, field-level error messages are a listed revisit trigger for DN-02. The team would then review that decision before building these screens.

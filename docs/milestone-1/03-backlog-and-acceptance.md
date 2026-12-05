# 03 — Product Backlog, Story Card & Acceptance Examples

> SE506 · Milestone 1 · Deliverable 1.3 · Textbook Chapter 3 (§3.6 epics/stories/INVEST, §3.7 acceptance criteria, §3.8 relative estimation) · Appendix C.2, C.3

---

## 1. Epics

| Epic | Name | Purpose | Items |
|---|---|---|---|
| E1 | **Consultation booking decisions** | The receptionist gets a correct, explainable decision for every booking request or availability question | US-01, US-02 |
| E2 | **Appointment lifecycle** | Appointments can be inspected per patient and ended correctly | US-03, US-04 |
| E3 | **Trusted reference data & delivery** | Inputs are recognised, and every change is checked automatically | US-05, EN-01 |

Epics group the direction of travel. They do not imply a package or a layer of the same name.

---

## 2. Ordered Product Backlog (6 items)

| Order | ID | Epic | Item | Relationship to the starter | Relative estimate (points) |
|---:|---|---|---|---|---:|
| 1 | **US-01** | E1 | As an outpatient **receptionist**, I want to **book an eligible, non-overlapping consultation** for a patient with a doctor, so that the doctor's time is allocated and the patient receives a confirmation | Core behaviour exists in the monolith but leaks (doc 02). Redesign and protect it; do not count it as new work twice | 3 |
| 2 | **US-02** | E1 | As an outpatient **receptionist**, I want to **inspect whether a doctor is free for one time slot without creating or modifying any appointment**, so that I can answer a patient's phone enquiry before committing to a booking | **No query operation exists.** Selected as the Sprint 1 thin vertical slice | 5 |
| 3 | **EN-01** | E3 | *Enabler:* automate the repository check gate (`scripts/check.sh` + GitHub Actions) so that every pull request proves the required deliverables are present and checks pass | Supplied in Sprint 0. A hosted passing run is still required | 2 |
| 4 | **US-03** | E2 | As a **receptionist**, I want to **list a patient's active appointments**, so that I can tell them when they are due and why a new booking hit their tier limit | Filtering and view are new work | 3 |
| 5 | **US-04** | E2 | As a **receptionist**, I want to **cancel a confirmed appointment**, so that the doctor's slot becomes free again and the patient's active count drops | Needs lifecycle states, cancellation authority and ID policy (S7) clarified first | 8 |
| 6 | **US-05** | E3 | As a **receptionist**, I want **unknown patient or doctor IDs to be rejected with a clear message**, so that appointments are never stored against people who do not exist | Depends on a patient/doctor registry source and a failure policy | 5 |

Points are relative, compared against US-01 (= 3). They are **not** converted into hours. Hours appear only in the task plan (doc 04).

### 2.1 Why this order

1. **US-01 first.** Every other story depends on stored appointments being correct. Its behaviour already exists, so the work is to redesign the leaks and confirm it with examples, not to rebuild it for credit.
2. **US-02 second.** This is the most valuable *new* outcome. Receptionists answer "is Dr X free at 10?" all day, and the query reuses `TimeSlot.overlaps` without needing lifecycle decisions. It is the smallest slice that goes through interaction → domain → stored state.
3. **EN-01 third, but prepared in Sprint 0.** It supports reliable delivery of US-02. We state this dependency openly instead of quietly moving technical work ahead of user value.
4. **US-03 before US-04.** Listing is read-only and low-risk. Cancellation changes counts and IDs and has open policy questions (who may cancel? can a past appointment be cancelled?).
5. **US-05 last for now.** Unknown IDs are harmless *only inside the controlled sample set* (assumption A-2). A real deployment would move US-05 up. "Low priority" is a context decision, not a claim that unknown IDs are safe.

### 2.2 INVEST check of the top stories

| Quality | US-01 Book consultation | US-02 Inspect doctor availability |
|---|---|---|
| **I**ndependent | Yes. It needs no other unfinished story | Mostly. It reads appointments created by US-01. For the demo the examples set up state with the existing booking behaviour. Dependency written down, not hidden |
| **N**egotiable | Message wording, console layout and the internal data structure can still be discussed. The overlap and tier rules (R-1…R-7) cannot | Single-doctor vs multi-doctor search, and the console vs table layout, are open. Read-only behaviour and `[start, end)` semantics are fixed |
| **V**aluable | Allocates the doctor's time and gives the patient a confirmation | Answers a phone enquiry in seconds with no risk of accidental booking |
| **E**stimable | Yes. The starter shows the shape. Risk is in the redesign (3 pts) | Yes, after DN-02 settled how invalid periods are reported (5 pts) |
| **S**mall | Fits one sprint with review | Fits Sprint 1 with buffer (doc 04: 12 h of a 15 h budget) |
| **T**estable | Yes: AC examples for confirm / overlap / adjacency / limit / duration | Yes: AQ-01…AQ-05 below, each with an observable result **and** the state afterwards |

**Concern found and resolved.** Our first draft of US-02 said "show the doctor's free slots for the day". That fails **S** and **E**: it needs doctor working hours, which are deferred under assumption A-3. We narrowed it to *one doctor, one slot*.

---

## 3. Thin Vertical Slice — Story Card (Template C.2)

<!-- Filled from Appendix C.2. Values are the team's Sprint 0 proposal. -->

# US-02: Inspect a doctor's availability without creating or modifying appointments

## Actor and value
As an outpatient **receptionist**, I want to see whether **one doctor** is free for **one stated time slot**, so that I can answer a patient's enquiry (in person or by phone) before I commit to a booking, with no risk of changing the schedule.

## Scope
- **In:** one doctor ID from the sample list (D1–D3), one date, one start time and one exclusive end time per enquiry. Result: `AVAILABLE`, `UNAVAILABLE`, or an identifiable `INVALID_PERIOD`. The thin path goes Wireframe View C → `AppointmentCoordinator.checkAvailability(...)` → current in-memory appointments.
- **Out (deferred):** searching several doctors, "next free slot" suggestions, doctor rosters/clinic hours, holding a slot, checking the patient's eligibility, any GUI beyond the console/wireframe.
- **Demonstration boundary:** a single scripted session with synthetic data. Records last only for that session (DN-01).

## Rules and assumptions
**Confirmed rules**
- C-2 / R-6: periods are `[start, end)`. Two slots that only touch (09:30 end, 09:30 start) do **not** overlap.
- R-1 / R-2: equal, reversed or cross-day start/end is an **invalid period** and is reported as `INVALID_PERIOD` (DN-02), never as "available".
- R-8: the enquiry must not create, change or remove any appointment. "Unchanged" means the **contents** are identical, not just the count.
- Only appointments for the **same doctor** matter. Other doctors' appointments never make a slot unavailable.

**Temporary assumptions**
- *(Temporary, A-3)* Doctors are bookable at any time of day. No working hours are checked.
- *(Temporary, A-6)* `AVAILABLE` is a snapshot, not a hold. A booking made a moment later may still be rejected, and the patient's tier eligibility is not checked by the enquiry.
- *(Temporary, A-2)* Doctor IDs come from the sample list and are matched exactly. An unknown doctor ID simply has no appointments, so it reports `AVAILABLE` (US-05 will change this).

## Acceptance examples
AQ-01 empty schedule → available · AQ-02 overlapping slot → unavailable · AQ-03 adjacent boundary → available · AQ-04 different doctor, same time → available · AQ-05 equal or reversed times → invalid period. In **every** example the stored appointments are unchanged. Full examples are in Section 4 below.

## Current support
None. The starter has only `book(...)`, which changes state. The query operation and its view are designed in doc 02 §4.4 and wireframe View C (doc 04).

## Dependencies and questions
- Depends on US-01's stored appointments to create the "given" state (dependency recorded under INVEST above).
- **Resolved at kickoff:** how is an invalid period reported? → result value `INVALID_PERIOD` (DN-02).
- **Open:** should an unknown doctor ID report "unknown doctor" instead of `AVAILABLE`? → deferred to US-05. Follow-up owner: Laven.
- **Open:** may a patient hold overlapping appointments with two different doctors (A-4)? This does not affect US-02, but it is recorded for US-01 refinement.

## Estimate
**5 points** (relative to US-01 = 3). Assumes one doctor per enquiry, no roster lookup, and the reuse of `TimeSlot.overlaps`. Discussed at the Sprint 0 planning meeting.

## Completion evidence
Not started. The planned evidence is: AQ-01…AQ-05 traced to AAA specifications and desk-checked against the UML model (Section 5), a reviewed pull request (doc 05 §3), a passing CI repository check on the integrated revision, and a repeatable walkthrough.

---

## 4. Five Acceptance Examples (Template C.3)

**Common setup for all examples (constructed sample data, not real patients):**
Date **2026-12-15**. Patients: P1 (Standard), P2 (Priority/Chronic). Doctors: D1, D2. "Booked" means stored through `book(...)`. Times are 24-hour local time, and every slot is `[start, end)`.

---

# AQ-01: An enquiry against an empty schedule reports the doctor available and changes nothing

## Given
The coordinator holds **no** appointments.

## When
The receptionist asks whether **D1** is free on 2026-12-15 for **[09:00, 09:30)**.

## Then
The result is **`AVAILABLE`**. View C shows "D1 is available 09:00–09:30. No appointment was created."

## State afterwards
**Unchanged.** The coordinator still holds zero appointments, and the next booking would still receive ID A1.

## Evidence
To be shown by a desk-check walkthrough of AAA specification AQ-01 against the UML model in Sprint 1 (Section 5), recorded in the pull request. None yet.

---

# AQ-02: An enquiry that overlaps an existing appointment reports the doctor unavailable and changes nothing

## Given
Appointment **A1**: P1 with **D1**, 2026-12-15 **[09:00, 09:30)**. It is the only stored appointment.

## When
The receptionist asks whether **D1** is free for **[09:15, 09:45)**.

## Then
The result is **`UNAVAILABLE`** (both slots include 09:15–09:29).

## State afterwards
**Unchanged.** A1 is the only stored appointment, and its ID, patient, doctor, start and end are identical to before. No appointment was added, removed or altered.

## Evidence
To be shown by a desk-check walkthrough of AAA specification AQ-02 in Sprint 1, recorded in the pull request. None yet.

---

# AQ-03: An enquiry that starts exactly at an existing appointment's exclusive end reports the doctor available

## Given
Appointment **A1**: P1 with **D1**, 2026-12-15 **[09:00, 09:30)**. It is the only stored appointment.

## When
The receptionist asks whether **D1** is free for **[09:30, 10:00)**.

## Then
The result is **`AVAILABLE`**. The slots touch at 09:30, but under `[start, end)` they do not overlap. *(The mirror case **[08:30, 09:00)**, which ends exactly where A1 begins, is also `AVAILABLE` and is checked in the same AAA block.)*

## State afterwards
**Unchanged.** A1 is the only stored appointment, with identical fields.

## Evidence
To be shown by a desk-check walkthrough of AAA specification AQ-03 in Sprint 1, recorded in the pull request. None yet.

---

# AQ-04: An enquiry for a different doctor at the same time reports that doctor available

## Given
Appointment **A1**: P1 with **D1**, 2026-12-15 **[09:00, 09:30)**. It is the only stored appointment.

## When
The receptionist asks whether **D2** is free for **[09:00, 09:30)**.

## Then
The result is **`AVAILABLE`**. Only D2's appointments are relevant, and D2 has none.

## State afterwards
**Unchanged.** A1 is the only stored appointment, with identical fields. Nothing was created for D2.

## Evidence
To be shown by a desk-check walkthrough of AAA specification AQ-04 in Sprint 1, recorded in the pull request. None yet.

---

# AQ-05: An enquiry with equal or reversed start and end times gives an identifiable invalid-period outcome and changes nothing

## Given
Appointment **A1**: P1 with **D1**, 2026-12-15 **[09:00, 09:30)**. It is the only stored appointment.

## When
The receptionist asks whether **D1** is free for **[10:00, 10:00)** *(equal times)*.
*(Second case in the same check: **[10:30, 10:00)**, reversed times.)*

## Then
For both cases the result is **`INVALID_PERIOD`**, not `AVAILABLE` and not an uncaught exception. View C shows "The end time must be after the start time. Nothing was checked or booked."

## State afterwards
**Unchanged.** A1 is the only stored appointment, with identical fields. No zero-length or negative appointment exists.

## Evidence
To be shown by a desk-check walkthrough of AAA specification AQ-05 in Sprint 1, recorded in the pull request. None yet.

---

## 5. AAA Test Specification for AQ-01…AQ-05 (design only, no code)

Each check follows **Arrange–Act–Assert** (§4.6). Every check asserts **both** the observed result **and** the unchanged state, by comparing a snapshot of `appointments()` taken before Act with one taken after. Because `Appointment` is an immutable value, list equality compares contents, not just size.

| Check | Arrange | Act (exactly one call) | Assert — result | Assert — state |
|---|---|---|---|---|
| AQ-01 | New coordinator. `before = appointments()` (empty) | `checkAvailability("D1", 15-12 09:00, 09:30)` | `== AVAILABLE` | `appointments().equals(before)`, size 0 |
| AQ-02 | New coordinator. `book(P1,"D1",09:00,09:30)` confirmed. `before = appointments()` | `checkAvailability("D1", 09:15, 09:45)` | `== UNAVAILABLE` | `appointments().equals(before)`, size 1 |
| AQ-03 | As AQ-02 | (a) `checkAvailability("D1", 09:30, 10:00)` (b) `checkAvailability("D1", 08:30, 09:00)` | both `== AVAILABLE` | `appointments().equals(before)` after each |
| AQ-04 | As AQ-02 | `checkAvailability("D2", 09:00, 09:30)` | `== AVAILABLE` | `appointments().equals(before)` |
| AQ-05 | As AQ-02 | (a) `checkAvailability("D1", 10:00, 10:00)` (b) `checkAvailability("D1", 10:30, 10:00)` | both `== INVALID_PERIOD`, and no exception escapes | `appointments().equals(before)` |
| Regression | As AQ-02, then run AQ-01…05 enquiries | `book(P2,"D1",09:30,10:00)` | `isConfirmed()` and the ID is **A2** | Proves that the enquiries did not consume an ID (INV-8, INV-9) |

**Traceability:** US-02 → AQ-01…AQ-05 → AAA specifications above → Sprint 1 desk-check walkthrough of each AAA specification against the UML model (simulated sprint: no implementation) → result recorded in the reviewed pull request.

**How a desk-check works without code:** the reader follows the Arrange steps on the object model (doc 02 §4), traces the single Act call through the classes, and writes down the result and the snapshot comparison. The reviewer repeats the trace independently. A mismatch is a finding.

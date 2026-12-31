# 01 — Project Vision, Scope Boundaries & Decision Notes

> SE506 · Project Milestone 1 (Sprint 0 — Kickoff) · Deliverable 1.1 · Textbook Chapter 4.1
> Domain: **Hospital Management — Outpatient Appointment & Consultation Booking**
> (Hospital-flavoured equivalent of starter Domain A. It needs written approval from the Module Leader in Week 1, as Section 2 of the specification requires.)

---

## 1. Vision Statement

Help a **hospital outpatient receptionist** make clear, explainable consultation-booking decisions for a small, controlled set of sample patients (Standard and Priority/Chronic tiers) and hospital doctors. Confirmed appointments can be inspected. A doctor's free time can be checked without changing anything. A conflicting, over-limit or malformed request never creates an overlapping, excess or invalid appointment record. All of this happens **inside one running, in-memory appointment coordinator**, during a single scripted demonstration session.

| Vision element | What it is in our project |
|---|---|
| Target actor | Outpatient receptionist (books on behalf of patients) |
| Observable improvement | Every request gives a visible, specific outcome (confirmed, doctor unavailable, active-limit reached, duration out of range, invalid period), and stored appointments never overlap for one doctor |
| Controlled operational boundary | One coordinator process, in-memory records, synthetic patients P1–P4 and doctors D1–D3, one receptionist at a time, no login, no persistence |

What the vision deliberately does **not** promise: a full hospital information system (wards, beds, billing, pharmacy, laboratory, electronic health records), authentication, survival after a restart, or safe use by several receptionists at once.

---

## 2. Scope Boundary Table

| Area | (1) Baseline Starter Capability | (2) Selected Next Vertical Slice — Sprint 1 | (3) Deliberately Deferred Capabilities |
|---|---|---|---|
| Booking a consultation | Monolithic `HospitalAppointmentManager.book(...)` stores a booking. Rules are partly enforced but leak (see doc 02) | Not rebuilt for credit. Redesigned in the UML model (doc 02); its behaviour is protected by US-01 examples | Rescheduling, recurring appointments, walk-in queue |
| Doctor availability enquiry | **None.** The only operation is `book`, which changes state | **US-02: Inspect a doctor's availability for one time slot without creating or modifying appointments** | Searching several doctors at once, "next free slot" suggestions, calendar view |
| Time model | `LocalDateTime` start and end held as two separate public fields with no validation | `TimeSlot` value object, `[start, end)` convention, end strictly after start, same calendar day | Doctor rosters / working hours, clinic opening hours, public holidays, time zones |
| Patient tiers & limits | Limits hard-coded as magic numbers inside one method | Limits named in `PatientTier`; checked by `TierPolicy` (used by US-01; not needed by US-02) | Tier changes over time, tier evidence/approval workflow |
| Storage | `ArrayList` inside the manager, exposed through a public getter | In-memory, read through an unmodifiable copy (Decision Note DN-01) | Database or file persistence, audit log |
| Identity | Free-text patient/doctor IDs, no validation | Synthetic sample IDs only (P1–P4, D1–D3) | US-05 unknown-ID rejection, real patient registry, medical record numbers |
| Appointment lifecycle | Every stored appointment counts as active forever | Unchanged in Sprint 1 | US-03 view a patient's active appointments, US-04 cancellation, completion / no-show states |
| User interface | `System.out.println` mixed into domain logic | Low-fidelity wireframes A, B, C (doc 04), thin console view planned | Web / mobile UI, printing appointment slips, SMS/email reminders |
| Users & security | None | None (single receptionist, trusted demo) | Login, roles (doctor / receptionist / admin), patient data privacy controls |
| Concurrency | Sequential calls in one process | Sequential calls in one process; no race-safety claim | Several receptionists booking the same doctor at the same moment |
| Wider hospital modules | — | — | Inpatient admission, bed/ward management, billing & insurance, pharmacy, laboratory, EHR |

---

## 3. Fixed Technical Constraints vs. Temporary Assumptions

### 3.1 Fixed technical constraints (chosen; changed only by a new decision)

| ID | Constraint | Reason |
|---|---|---|
| C-1 | The design is expressed in **Java 17** terms (types such as `LocalDateTime`, `List`, `Optional`), as plain OO classes with no frameworks | Module standard. The optional Java implementation is **not selected** for this milestone: the team delivers design, planning and a simulated sprint only |
| C-2 | Time slots use **`LocalDateTime`**, minute precision, and the half-open convention **`[start, end)`**: start included, end excluded | Lets two appointments touch (09:00–09:30 and 09:30–10:00) without overlapping. The adjacency acceptance example AQ-03 can test it |
| C-3 | All Milestone 1 deliverables are **Markdown + Mermaid** in one Git repository with a CI gate | Module specification §3–4 |
| C-4 | One coordinator, sequential calls, single process | Teaching boundary. We claim nothing about concurrent safety |

### 3.2 Confirmed domain rules (agreed for the controlled demo)

| ID | Rule |
|---|---|
| R-1 | A slot's end must be strictly after its start. Equal or reversed times are an **invalid period** |
| R-2 | A slot must start and end on the same calendar day |
| R-3 | Minimum consultation length is **15 minutes** for every tier |
| R-4 | **Standard** patient: at most **2** active appointments, each at most **30 minutes** |
| R-5 | **Priority/Chronic** patient: at most **4** active appointments, each at most **60 minutes** |
| R-6 | Two appointments for the **same doctor** must not overlap. Touching at a boundary is allowed (C-2) |
| R-7 | Active counts are taken **before** the new appointment is added |
| R-8 | An availability enquiry **never** creates, changes or removes an appointment |

### 3.3 Temporary assumptions (each one has an owner and a revisit trigger)

| ID | Assumption (temporary) | Revisit trigger | Owner |
|---|---|---|---|
| A-1 | Every stored appointment is active (no cancellation or completion yet) | When US-03/US-04 are pulled into a sprint | Product owner role |
| A-2 | Patients P1–P4 and doctors D1–D3 come from a supplied sample list; IDs are matched exactly | Before input is opened to arbitrary IDs (US-05) | Modelling lead |
| A-3 | Doctors are available at any time of day. No roster or clinic hours are modelled | When a clinic supervisor asks for working-hours rules, or a demo example needs one | Product owner role |
| A-4 | A patient *may* hold two appointments with different doctors at the same time. Patient-side overlap is not checked yet | First stakeholder feedback session. Recorded as an open question, not a rule | Product owner role |
| A-5 | No cleaning or turnover gap between consultations | If the clinic says back-to-back slots are unrealistic, add it as a candidate rule with examples. Do not add it silently | Modelling lead |
| A-6 | An availability answer is a snapshot, not a hold. A later booking may still fail | If receptionists ask for slot holds or reservations | Product owner role |

---

## 4. Decision Notes

### DN-01: Keep appointments in memory for Sprint 0 and Sprint 1

| Field | Content |
|---|---|
| **Choice** | Store appointments in a private `List<Appointment>` inside one `AppointmentCoordinator`. Readers receive an unmodifiable snapshot (`List.copyOf`) |
| **Rationale** | The questions for the first two sprints concern booking **decisions** (overlap, tier limits, invalid periods, read-only enquiry), not persistence. A database would add setup, configuration and failure modes without helping to answer those questions |
| **Alternatives considered** | (a) File or SQLite store: survives a restart, but no selected story needs that yet. (b) Leave it implicit: the first person who restarts the demo would be surprised |
| **Current limitation** | Restarting the program loses every appointment, and appointment IDs start again from A1. Only one process and one receptionist can use the data |
| **Revisit trigger** | A selected story needs appointments to survive a restart, **or** two receptionists must see the same schedule at once, **or** the Module Leader's later milestone introduces a persistence/integration boundary |
| **Status / validation** | Proposed by Zhin at kickoff. Assigned reviewer: Laven |

### DN-02: Report an invalid period as an identifiable result value, not an uncaught exception

| Field | Content |
|---|---|
| **Choice** | `TimeSlot` keeps its own invariant: its constructor throws `IllegalArgumentException` if `end` is not after `start`, so an invalid `TimeSlot` object can never exist. The **coordinator's public operations** check the two times first and return an identifiable outcome instead: `AvailabilityResult.INVALID_PERIOD` for an enquiry, `OutcomeType.INVALID_PERIOD` for a booking. Nothing is stored |
| **Rationale** | Acceptance example AQ-05 needs an *identifiable invalid-period outcome* that the console view can explain to the receptionist. An exception escaping to the console would be hard to show and easy to confuse with a crash. Keeping the throw inside `TimeSlot` still guarantees the invariant for every other caller |
| **Alternatives considered** | (a) Let the exception reach the caller: simplest, but the view must catch it, and it mixes "bad input" with "program bug". (b) `Optional<TimeSlot>` factory: hides *why* creation failed |
| **Current limitation** | Only the "end not after start" and "different calendar day" cases are reported as `INVALID_PERIOD`. Null times are treated as programming errors (`NullPointerException`), not user errors. Malformed text input (for example "9 o'clock") belongs to the future console layer, not the coordinator |
| **Revisit trigger** | A web or other UI layer needs field-level error messages, **or** more invalid-input kinds appear (past dates, outside clinic hours) and one enum value is no longer specific enough |
| **Status / validation** | Proposed by Laven at kickoff. Assigned reviewer: Zhin |
---

## 5. Glossary

| Term | Meaning in this project |
|---|---|
| Active appointment | A confirmed appointment that still counts towards the patient's tier limit (all stored appointments, until cancellation exists) |
| Time slot [start, end) | A period that includes its start time but not its end time, so 09:00–09:30 and 09:30–10:00 do not overlap |
| Tier | The patient category (Standard or Priority/Chronic) that decides the active-appointment limit and the maximum slot length |
| Availability enquiry | A read-only question "is this doctor free for this slot?" that never creates, changes or removes an appointment |

## 6. System Context and Use Cases

These two diagrams put the scope table into pictures. Figure 2.1 shows who talks to the system and what stays outside it. Figure 2.2 shows what the receptionist can do now and what waits in the backlog.

![Figure 2.1. System context diagram. One actor, one system, one source of sample data. Grey dashed parts are outside the milestone boundary.](images/figure-2-1.png)

*Figure 2.1. System context diagram. One actor, one system, one source of sample data. Grey dashed parts are outside the milestone boundary.*

The patient never uses the system directly. The receptionist asks on the patient's behalf, which is why the receptionist is the only actor in Figure 2.2.

![Figure 2.2. Use case diagram. Solid ovals are designed now (US-01, US-02). Dashed ovals are backlog items US-03 to US-05.](images/figure-2-2.png)

*Figure 2.2. Use case diagram. Solid ovals are designed now (US-01, US-02). Dashed ovals are backlog items US-03 to US-05.*

Checking availability includes the period check and the conflict check, but not the tier check. This matches Section 4.4 of [02 — Initial Domain Model](02-initial-domain-model.md): an enquiry takes no patient, so it cannot say whether a patient is allowed to book.

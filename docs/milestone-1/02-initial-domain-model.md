# 02 — Initial Object-Oriented Domain Model & Encapsulation Fix

> SE506 · Milestone 1 · Deliverable 1.2 · Textbook Chapter 2 (§2.2 invariants, §2.3 encapsulation, §2.4 cohesion/coupling, §2.5 composition, §2.6 UML class diagrams)

---

## 1. The Starter Monolith (what we inherit)

Our domain's starting point is one class, `HospitalAppointmentManager`, plus a plain record class `Booking`. The team has chosen the design-only delivery mode, so the starter is described here by its **structure and behaviour**, not by code. The smell IDs (S1–S7) are used again in §2.

| Starter element | What it does today (as-is) | Smell |
|---|---|---|
| `getBookings()` | Returns the manager's own internal `ArrayList` of bookings, the live object itself, not a copy | S1 |
| `Booking` record | Holds `id`, `patientId`, `doctorId`, `start` and `end` as **public, non-final fields** that any caller can reassign | S2 |
| `book(...)` time handling | Receives `start` and `end` as two separate values and works out the minutes between them **without checking** that the end comes after the start. A reversed period gives a negative length, which then passes the "at most 30 minutes" test | S3 |
| `book(...)` tier rules | Compares the tier as free text (`"STANDARD"` / `"PRIORITY"`) and hard-codes the limits **2 / 30 min** and **4 / 60 min** inside the method | S4 |
| `book(...)` overall | In one method: counts the patient's bookings, applies tier rules, loops over every booking to detect a doctor overlap, creates the booking, and prints messages with `System.out.println` | S5 |
| `book(...)` result | Returns only `true` / `false` and prints the same vague "Booking refused." for both the limit failure and the duration failure | S6 |
| `book(...)` ID creation | Makes the new ID from the list length, `"B" + (size + 1)` | S7 |

### 1.1 Starter class diagram (as-is, showing the smells)

```mermaid
classDiagram
    direction LR
    class HospitalAppointmentManager {
        -List~Booking~ bookings
        +getBookings() List~Booking~
        +book(String patientId, String tier, String doctorId, LocalDateTime start, LocalDateTime end) boolean
    }
    class Booking {
        +String id
        +String patientId
        +String doctorId
        +LocalDateTime start
        +LocalDateTime end
    }
    HospitalAppointmentManager "1" --> "0..*" Booking : stores and exposes
```

*Figure 2.1 Starter model. The `+` on every `Booking` attribute is the problem: any caller can rewrite a stored booking.*

---

## 2. Encapsulation & Invariants Diagnosis

### 2.1 Smells and leaks found in the starter

| ID | Smell / leak | Concrete harm (a scenario) | Fix in our design |
|---|---|---|---|
| S1 | `getBookings()` returns the **internal mutable `ArrayList`** | `manager.getBookings().clear()` deletes every appointment. `getBookings().add(...)` inserts an overlapping booking that never passed the rules | `AppointmentCoordinator.appointments()` returns `List.copyOf(...)`, an unmodifiable snapshot. The only way to add is `book(...)` |
| S2 | `Booking` has **public mutable fields** | After D1 is booked 09:00–09:30, a caller sets `b.start = 09:15` on another booking. Two overlapping records now exist without any check | `Appointment` is immutable: `private final` fields, no setters, created only by the coordinator |
| S3 | **No time-interval invariant.** `start`/`end` are loose fields, so end ≤ start is accepted | A 0-minute or reversed booking (10:30–10:00) is stored. Its negative duration even passes the "≤ 30 min" check | `TimeSlot` value object: the constructor takes both times together and rejects `end ≤ start` and cross-day slots |
| S4 | **Tier limits hard-coded** (2, 4, 30, 60) as magic numbers and tier as a free string | A typo `"Standard"` skips every tier check. Changing a limit means editing booking logic | `PatientTier` enum carries `maxActive` / `maxMinutes`. `TierPolicy` owns the decision and the 15-minute minimum |
| S5 | **Mixed responsibilities**: counting, tier rules, overlap check, ID generation and `System.out` in one method (low cohesion) | Translating a message or adding a rule forces an edit to the same method. No check can read the outcome without capturing console output | The coordinator decides. `TierPolicy` judges the numbers. `TimeSlot` judges overlap. `ConsoleView` formats text |
| S6 | **No confirmation/result value object.** Returns `boolean` and prints one vague "refused" for both the limit and duration failures | The receptionist cannot tell the patient *why*, and tests cannot tell the failure kinds apart | `BookingOutcome` (type + appointment ID + reason) and `AvailabilityResult` for enquiries |
| S7 | **ID derived from `bookings.size() + 1`** | Once cancellation (US-04) exists, removing B1 and adding again would create a second "B2" | Coordinator keeps a private `nextNumber` counter that only increases |

### 2.2 Domain invariants and who keeps each one true

| ID | Invariant | Responsible class | How it is kept |
|---|---|---|---|
| INV-1 | A time slot's end is strictly after its start | `TimeSlot` | Constructor validation. No setters, so no half-valid state ever exists |
| INV-2 | A time slot starts and ends on the same calendar day | `TimeSlot` | Constructor validation |
| INV-3 | A consultation lasts at least 15 minutes and at most the tier maximum (30 Standard / 60 Priority-Chronic) | `TierPolicy` (+ `PatientTier` limits) | `check(...)` returns `DURATION_OUT_OF_RANGE` |
| INV-4 | A patient never holds more active appointments than the tier allows | `AppointmentCoordinator` counts, `TierPolicy` decides | Count is taken **before** adding (R-7). Neither class can do this alone: the policy has no records, and the coordinator should not own the numbers |
| INV-5 | No two stored appointments for the same doctor overlap (`[start, end)`) | `AppointmentCoordinator` (using `TimeSlot.overlaps`) | Check-before-add inside the only mutating method |
| INV-6 | A stored appointment never changes after creation | `Appointment` | Immutable: `final` class, `private final` fields |
| INV-7 | The stored collection changes only through `book(...)` | `AppointmentCoordinator` | Private list. `appointments()` returns an unmodifiable copy |
| INV-8 | Appointment IDs are unique within one running coordinator | `AppointmentCoordinator` | Monotonic `nextNumber` counter |
| INV-9 | An availability enquiry leaves every stored appointment unchanged (contents, not just count) | `AppointmentCoordinator` | `checkAvailability(...)` only reads the list. It never calls `add` or `remove` |

---

## 3. UML Class Diagram — Proposed Design (Section 2.6)

```mermaid
classDiagram
    direction TB

    class ConsoleView {
        <<boundary>>
        +showOutcome(BookingOutcome outcome) void
        +showAvailability(String doctorId, AvailabilityResult result) void
    }

    class AppointmentCoordinator {
        -int nextNumber
        +book(Patient patient, String doctorId, LocalDateTime start, LocalDateTime endExclusive) BookingOutcome
        +checkAvailability(String doctorId, LocalDateTime start, LocalDateTime endExclusive) AvailabilityResult
        +appointments() List~Appointment~
        -activeCountFor(String patientId) int
        -hasConflict(String doctorId, TimeSlot slot) boolean
        -isValidPeriod(LocalDateTime start, LocalDateTime endExclusive) boolean
    }

    class TierPolicy {
        -int minMinutes = 15
        +check(PatientTier tier, int activeAppointments, long minutes) RuleVerdict
    }

    class Appointment {
        <<immutable>>
        -String id
        -String patientId
        -String doctorId
        +id() String
        +patientId() String
        +doctorId() String
        +slot() TimeSlot
        +occupies(String doctorId, TimeSlot other) boolean
    }

    class TimeSlot {
        <<value object>>
        -LocalDateTime start
        -LocalDateTime endExclusive
        +TimeSlot(LocalDateTime start, LocalDateTime endExclusive)
        +start() LocalDateTime
        +endExclusive() LocalDateTime
        +overlaps(TimeSlot other) boolean
        +durationMinutes() long
    }

    class Patient {
        <<immutable>>
        -String id
        +id() String
        +tier() PatientTier
    }

    class PatientTier {
        <<enumeration>>
        STANDARD
        PRIORITY_CHRONIC
        +maxActive() int
        +maxMinutes() int
    }

    class BookingOutcome {
        <<value object>>
        -String appointmentId
        -String reason
        +confirmed(Appointment appointment)$ BookingOutcome
        +rejected(OutcomeType type, String reason)$ BookingOutcome
        +type() OutcomeType
        +isConfirmed() boolean
        +appointmentId() Optional~String~
        +reason() String
    }

    class OutcomeType {
        <<enumeration>>
        CONFIRMED
        REJECTED_DOCTOR_UNAVAILABLE
        REJECTED_ACTIVE_LIMIT
        REJECTED_DURATION
        INVALID_PERIOD
    }

    class RuleVerdict {
        <<enumeration>>
        ALLOWED
        ACTIVE_LIMIT_REACHED
        DURATION_OUT_OF_RANGE
    }

    class AvailabilityResult {
        <<enumeration>>
        AVAILABLE
        UNAVAILABLE
        INVALID_PERIOD
    }

    ConsoleView ..> AppointmentCoordinator : calls
    ConsoleView ..> BookingOutcome : formats
    AppointmentCoordinator "1" *-- "0..*" Appointment : stores
    AppointmentCoordinator "1" --> "1" TierPolicy : uses
    AppointmentCoordinator ..> Patient : reads tier
    AppointmentCoordinator ..> BookingOutcome : creates
    AppointmentCoordinator ..> AvailabilityResult : returns
    Appointment "1" *-- "1" TimeSlot : occupies
    Patient "0..*" --> "1" PatientTier : belongs to
    TierPolicy ..> PatientTier : reads limits
    TierPolicy ..> RuleVerdict : returns
    BookingOutcome "0..*" --> "1" OutcomeType : type
```

*Figure 2.2 Proposed design for Sprint 1. Selected classes only: constructors, `equals`/`hashCode` and trivial accessors are left out where the explanation does not need them (§2.6: "you can trust a diagram for what it shows").*

### 3.1 How to read the diagram

| Notation | Meaning in this model |
|---|---|
| `+` / `-` | Public / private member. Every attribute is private, and every class that holds state exposes behaviour, not fields |
| `AppointmentCoordinator "1" *-- "0..*" Appointment` | **Composition.** One coordinator stores zero or more appointments. Each appointment belongs to exactly one coordinator, which creates it and controls its lifetime |
| `Appointment "1" *-- "1" TimeSlot` | **Composition.** Every appointment has exactly one slot. The slot is an immutable value, so the appointment *is not* a slot (§2.5 has-a, not is-a) |
| `AppointmentCoordinator "1" --> "1" TierPolicy` | **Association** (navigable from coordinator). The coordinator *has* a policy instead of inheriting from it |
| `Patient "0..*" --> "1" PatientTier` | Many patients share one tier constant. Each patient has exactly one tier |
| `..>` dashed arrow | **Dependency.** Uses the type as a parameter or return value only. No stored reference |
| Class-typed fields | Drawn **only as lines**, never also as attributes. For example, there is no `-TimeSlot slot` attribute in `Appointment` (§2.6 rule: do not say it twice) |
| `<<value object>>`, `<<immutable>>` | Equality by value. No setters. A new value is a new object |
| `$` in Mermaid / <u>underlined</u> in UML | Static (class-level) factory method |

### 3.2 Why this design fixes the leaks (coupling & cohesion)

| Likely change request | Where it lands now | Before (starter) |
|---|---|---|
| Change the Standard tier's limit from 2 to 3 | `PatientTier.STANDARD` only | Inside `book(...)` |
| Add a 5-minute turnover gap between consultations | `AppointmentCoordinator.hasConflict` / `TimeSlot` (as a new, documented rule) | Inside `book(...)` |
| Translate messages to Kurdish/Arabic | `ConsoleView` only | Inside `book(...)` |
| Persist appointments in a database (DN-01 trigger) | Coordinator's private storage. Callers keep using `appointments()` | Every caller that touched the raw list |

We deliberately did **not** add a repository interface, a service layer or an inheritance hierarchy (for example `PriorityAppointment extends Appointment`). Tier is a *policy about whether a booking may be created*, not a different kind of appointment (§2.5). Extra layers would solve no problem the current stories have.

---

## 4. Scenario Responsibility Walkthrough

**Shared starting state.** Empty coordinator. Sample data: P1 = Standard, P2 = Priority/Chronic. Doctors D1, D2. Date 2026-12-15.

### 4.1 Scenario 1 — Valid request (confirmed)

Receptionist books **P1 with D1, [09:00, 09:30)**.

| Step | Object & call | Invariant protected here | Result |
|---|---|---|---|
| 1 | `ConsoleView` passes the input to `coordinator.book(P1, "D1", 09:00, 09:30)` | — (the view holds no rules) | — |
| 2 | `AppointmentCoordinator.isValidPeriod(09:00, 09:30)` | INV-1, INV-2 (pre-check, DN-02) | valid → continue |
| 3 | `new TimeSlot(09:00, 09:30)` | INV-1, INV-2 (constructor guarantee) | slot of 30 min |
| 4 | `coordinator.activeCountFor("P1")` | INV-4 (count **before** adding, R-7) | 0 |
| 5 | `tierPolicy.check(STANDARD, 0, 30)` | INV-3, INV-4 (15 ≤ 30 ≤ 30, 0 < 2) | `ALLOWED` |
| 6 | `coordinator.hasConflict("D1", slot)` → each stored `appointment.occupies("D1", slot)` → `TimeSlot.overlaps` | INV-5 | no stored appointments → `false` |
| 7 | Coordinator creates `Appointment("A1", "P1", "D1", slot)` with `nextNumber` → 2, and adds it to its private list | INV-6, INV-7, INV-8 | 1 stored appointment |
| 8 | Returns `BookingOutcome.confirmed(A1)` → `ConsoleView.showOutcome` prints "Confirmed A1 · P1 · D1 · 2026-12-15 [09:00, 09:30)" | Presentation only | **CONFIRMED** |

**State afterwards:** exactly one appointment, A1.

### 4.2 Scenario 2 — Conflicting request (rejected, state unchanged)

Starting from the state above, receptionist books **P2 with D1, [09:15, 09:45)**.

| Step | Object & call | Invariant protected here | Result |
|---|---|---|---|
| 1 | `coordinator.book(P2, "D1", 09:15, 09:45)` | — | — |
| 2 | `isValidPeriod` → `new TimeSlot(09:15, 09:45)` | INV-1, INV-2 | valid, 30 min |
| 3 | `activeCountFor("P2")` | INV-4 | 0 |
| 4 | `tierPolicy.check(PRIORITY_CHRONIC, 0, 30)` | INV-3, INV-4 (30 ≤ 60, 0 < 4) | `ALLOWED` |
| 5 | `hasConflict("D1", slot)` → `A1.occupies("D1", [09:15, 09:45))` → `[09:00,09:30).overlaps([09:15,09:45))`: `09:00 < 09:45 && 09:15 < 09:30` | **INV-5** | `true` (both include 09:15–09:30) |
| 6 | Coordinator returns `BookingOutcome.rejected(REJECTED_DOCTOR_UNAVAILABLE, "D1 already has an appointment overlapping 09:15–09:45")` **without** calling `add` and **without** changing `nextNumber` | INV-7, INV-8 | **REJECTED_DOCTOR_UNAVAILABLE** |

**State afterwards:** unchanged. A1 is still the only appointment, and its fields are identical. The next confirmed booking will be A2.

### 4.3 Order of checks (confirmed design rule)

1. Period validity (`INVALID_PERIOD`)
2. Tier policy (`REJECTED_ACTIVE_LIMIT` / `REJECTED_DURATION`)
3. Doctor conflict (`REJECTED_DOCTOR_UNAVAILABLE`)

When several checks would fail, the receptionist sees the **first** failing reason. Example: a Standard patient with 2 active appointments who asks for an occupied slot sees `REJECTED_ACTIVE_LIMIT`. US-01's acceptance examples will pin this order down.

### 4.4 The availability enquiry (US-02) uses the same objects, read-only

`checkAvailability("D1", start, end)` → `isValidPeriod` (else `INVALID_PERIOD`) → `new TimeSlot(...)` → `hasConflict(...)` → `UNAVAILABLE` or `AVAILABLE`. It does **not** take a patient, does **not** call `TierPolicy`, and does **not** touch the list or `nextNumber` (INV-9). An "available" answer says nothing about whether a particular patient is *eligible* to book (assumption A-6).

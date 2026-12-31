[01-smells-and-solid-model.md](https://github.com/user-attachments/files/36268766/01-smells-and-solid-model.md)
<!-- SE506 Milestone 2 · Deliverable 2.1 · Section 2 of the Milestone 2 report (Zhin and Laven) -->

# Context for this document

## Sample data used throughout

Constructed sample data, not real patients: patients **P1** (Standard) and **P2** (Priority/Chronic); doctors **D1** and **D2**; consultation date **2026-12-15**. Unless a test says otherwise, the fixed clinic clock reads **2026-12-14 08:00** (the day before). All slots use the half-open convention `[start, end)` from constraint C-2.

## Booking rules in force for Sprint 1

| **ID**   | **Rule**                                                                 | **Status**    |
|----------|--------------------------------------------------------------------------|---------------|
| R-1, R-2 | End strictly after start; same calendar day                              | From M1       |
| R-3      | Minimum consultation 15 minutes (all tiers)                              | From M1       |
| R-4      | Standard: max 2 active appointments, each max 30 minutes                 | From M1       |
| R-5      | Priority/Chronic: max 4 active appointments, each max 60 minutes         | From M1       |
| R-6      | No overlap for one doctor; touching at a boundary is allowed             | From M1       |
| R-7      | Active count taken before the new appointment is added                   | From M1       |
| R-8      | An availability enquiry never changes stored appointments                | From M1       |
| R-9      | Booking start must not be earlier than the clinic clock's `now()`        | New, Sprint 1 |
| R-10     | One confirmation per confirmed booking; none for rejections or enquiries | New, Sprint 1 |

**Order of checks in** `BookingCoordinator.book(...)`**:** (1) period validity → `INVALID_PERIOD`; (2) past date → `REJECTED_PAST_DATE`; (3) tier policy → `REJECTED_ACTIVE_LIMIT` or `REJECTED_DURATION`; (4) doctor conflict → `REJECTED_DOCTOR_UNAVAILABLE`; (5) store; (6) notify once. The first failing check decides the outcome.

![Figure 1.1](images/figure-1-1.png)

*Figure 1.1. Use case diagram for the Sprint 1 scope. New in this milestone: the past-date check and the confirmation (R-9, R-10).*

# 2. Deliverable 2.1: Code-Smell Diagnosis & SRP / OCP / LSP Design Model

*Specification mapping: Deliverable 2.1 · Textbook Chapter 5 (§5.1 change pressure, §5.2 SRP, §5.3 OCP, §5.4–5.5 contracts and LSP, §5.7 when to stop)*

The starter coordinator `HospitalAppointmentManager` has six independent reasons to change and six structural smells. The refactoring gives each reason to change its own class or interface, so that a new tier, a new storage technology or a new notification channel can be added without editing `BookingCoordinator`.

## 2.1 Change-pressure analysis (§5.1)

A change pressure is a reason, coming from a real stakeholder, why a piece of code would have to be edited. Every pressure below currently lands inside the one method `book(...)`.

| **ID** | **Change pressure**          | **Who asks for it**                 | **Example request**                                                      | **Lands today in**                                                        |
|--------|------------------------------|-------------------------------------|--------------------------------------------------------------------------|---------------------------------------------------------------------------|
| CP-1   | Patient-tier rules           | Outpatient clinic manager           | "Raise Standard patients to 3 active appointments" or "Add a Staff tier" | `book(...)`: string comparison and magic numbers 2/30, 4/60               |
| CP-2   | Storage technology           | Hospital IT (DN-01 revisit trigger) | "Appointments must survive a restart; use the hospital database"         | `book(...)` and every caller of the public `ArrayList`                    |
| CP-3   | Patient notification channel | Patient services office             | "Send the confirmation by SMS, later by WhatsApp"                        | `System.out.println` inside `book(...)`                                   |
| CP-4   | Time-based rules             | Clinic supervisor                   | "Do not accept bookings in the past"; later "only within clinic hours"   | Nowhere yet; would be added inside `book(...)` with `LocalDateTime.now()` |
| CP-5   | Message wording and language | Reception staff                     | "Show results in Kurdish and Arabic"                                     | Text literals inside `book(...)`                                          |
| CP-6   | Appointment ID scheme        | Medical records office              | "IDs must be unique even after cancellation" (US-04)                     | `"B" + (size + 1)` inside `book(...)`                                     |

## 2.2 Structural smell diagnosis

| **ID** | **Smell (Ch. 5 name)**                                   | **Evidence in the starter**                                                                                                            | **Harm**                                                                                                                     | **Fixed by**                                                                                                                   |
|--------|----------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|
| SM-1   | **God Class**                                            | `HospitalAppointmentManager` validates times, applies tier rules, detects overlaps, stores bookings, generates IDs and prints messages | Six change pressures (CP-1 to CP-6) all edit one class; two students editing it in parallel always conflict                  | Split into `BookingCoordinator`, `AvailabilityQuery`, `BookingPolicy`, `AppointmentStore`, `NotificationSender`, `ConsoleView` |
| SM-2   | **Long Method**                                          | `book(...)` holds counting, two tier branches, an overlap loop, creation, ID generation and printing in one body                       | Cannot test the overlap rule without also passing the tier rule; one failure message covers two causes (smell S6 from M1)    | Coordinator becomes a short sequence of named steps; each rule lives in the class that owns it                                 |
| SM-3   | **Divergent Change**                                     | CP-1 (tiers), CP-3 (notification) and CP-5 (wording) all edit the same method for unrelated reasons                                    | A wording change can break a tier rule; review cannot isolate the risk                                                       | SRP split (Responsibility Allocation Table below)                                                                              |
| SM-4   | **Primitive Obsession**                                  | Tier passed as free text `"STANDARD"`; a slot passed as two loose `LocalDateTime` values; outcome returned as `boolean`                | `"Standard"` (typo) skips every tier check; reversed times pass the duration test                                            | `PatientTier` enum, `TimeSlot` value object, `BookingOutcome` with `OutcomeType`                                               |
| SM-5   | **Switch on type** (conditional instead of polymorphism) | `if (tier.equals("STANDARD")) … else if (tier.equals("PRIORITY")) …`; the M1 `TierPolicy.check` still switches on `PatientTier`        | Every new tier reopens a tested method (violates OCP)                                                                        | `BookingPolicy` interface + one class per tier, chosen from a map                                                              |
| SM-6   | **Hidden dependency** (concrete coupling)                | Console output hard-wired with `System.out`; the planned past-date rule would call `LocalDateTime.now()` directly                      | Results cannot be checked without capturing console output; a past-date test would pass or fail depending on the day it runs | Injected `NotificationSender` and `ClinicClock` (Section 3)                                                                    |

## 2.3 SRP & OCP refactoring model (§5.2–5.3)

### Before: the starter monolith

```mermaid
classDiagram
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
    HospitalAppointmentManager "1" *-- "0..*" Booking : stores and exposes
    note for HospitalAppointmentManager "Inside book(...): SM-1 God Class, SM-2 Long Method,\nSM-3 Divergent Change, SM-4 Primitive Obsession,\nSM-5 Switch on type, SM-6 Hidden dependency (System.out)"
```

Figure 2.1. Everything that can change is inside `HospitalAppointmentManager.book(...)`, and `Booking` exposes public mutable fields (filled diamond = composition).

![Figure 2.1](images/figure-2-1.png)

*Figure 2.1. Before: the starter monolith. Everything that can change is inside book(...), and Booking has public mutable fields.*

### After: Sprint 1 SOLID design

```mermaid
classDiagram
    class NotificationSender {
        <<interface>>
        +sendConfirmation(ConfirmationMessage msg)
    }
    class ConsoleView {
        +run()
    }
    class BookingCoordinator {
        +book(BookingRequest request) BookingOutcome
        -nextId() String
    }
    class AvailabilityQuery {
        +check(String doctorId, LocalDateTime start, LocalDateTime end) AvailabilityResult
    }
    class BookingPolicy {
        <<interface>>
        +evaluate(PolicyFacts facts) PolicyDecision
    }
    class ClinicClock {
        <<interface>>
        +now() LocalDateTime
    }
        class AppointmentStore {
        <<interface>>
        +countActiveFor(String patientId) int
        +all() List~Appointment~
        +add(Appointment appointment)
    }
    class AppointmentReader {
        <<interface>>
        +forDoctor(String doctorId) List~Appointment~
    }
    class StandardPatientPolicy {
        maxActive = 2
        maxMinutes = 30
    }
    class PriorityChronicPatientPolicy {
        maxActive = 4
        maxMinutes = 60
    }
    ConsoleView --> BookingCoordinator
    ConsoleView --> AvailabilityQuery
    BookingCoordinator --> NotificationSender : notifier
    BookingCoordinator --> BookingPolicy : policies (map)
    BookingCoordinator --> ClinicClock : clock
    BookingCoordinator --> AppointmentStore : store
    AvailabilityQuery --> AppointmentReader : reader
    AppointmentStore --|> AppointmentReader
    StandardPatientPolicy ..|> BookingPolicy
    PriorityChronicPatientPolicy ..|> BookingPolicy
```

Figure 2.2. Each reason to change now has its own type. Value objects (`BookingRequest`, `TimeSlot`, `Appointment`, `BookingOutcome`, `PolicyFacts`, `ConfirmationMessage`) are immutable records with no behaviour beyond validation and are left out here; the concrete adapters are shown in Figure 3.1. Solid arrow: association injected through the constructor; dashed line with hollow triangle: realizes; solid line with hollow triangle: extends; blue: the only class that writes appointments.

![Figure 2.2](images/figure-2-2.png)

*Figure 2.2. After: the Sprint 1 SOLID design. BookingCoordinator is the only class that adds appointments, and it reaches every collaborator through an interface. Value objects are in Figure 2.4.*

### Responsibility Allocation Table

| **Responsibility**                                    | **Before (owner)**                              | **After (owner)**                                                                        | **Principle**                   | **Change pressure absorbed** |
|-------------------------------------------------------|-------------------------------------------------|------------------------------------------------------------------------------------------|---------------------------------|------------------------------|
| Keep a slot valid (end after start, same day)         | Nobody (S3)                                     | `TimeSlot` constructor                                                                   | Encapsulation (M1)              | —                            |
| Decide whether two slots overlap under `[start, end)` | Loop inside `book(...)`                         | `TimeSlot.overlaps(other)`                                                               | SRP                             | CP-4 (future turnover gap)   |
| Decide if a tier may book (active limit, duration)    | `book(...)` with magic numbers                  | `BookingPolicy` implementations: `StandardPatientPolicy`, `PriorityChronicPatientPolicy` | SRP + OCP                       | CP-1                         |
| Choose which policy applies                           | `if/else` on a string                           | `Map<PatientTier, BookingPolicy>` built in the Composition Root                          | OCP                             | CP-1                         |
| Reject a start in the past                            | Not present                                     | `BookingCoordinator`, reading `ClinicClock.now()`                                        | DIP                             | CP-4                         |
| Order the checks and create the appointment           | `book(...)`                                     | `BookingCoordinator.book(BookingRequest)`                                                | SRP (coordination only)         | —                            |
| Generate unique appointment IDs                       | `"B" + (size + 1)`                              | `BookingCoordinator` private monotonic counter (`A1`, `A2`, …)                           | SRP                             | CP-6                         |
| Answer "is the doctor free?" without changing data    | Not present                                     | `AvailabilityQuery.check(doctorId, start, end)`                                          | SRP + ISP (read-only interface) | —                            |
| Hold appointments                                     | Public `ArrayList`                              | `AppointmentStore` interface; `InMemoryAppointmentStore` for Sprint 1                    | DIP                             | CP-2                         |
| Tell the patient the booking is confirmed             | `System.out.println`                            | `NotificationSender` interface; `ConsoleNotificationSender` for Sprint 1                 | DIP + ISP                       | CP-3                         |
| Turn outcomes into words for the receptionist         | Text inside `book(...)`                         | `ConsoleView`                                                                            | SRP                             | CP-5                         |
| Assemble all objects                                  | `new` calls scattered in `book(...)` and `main` | `HospitalBookingApp` (Composition Root)                                                  | DIP                             | CP-2, CP-3                   |

**OCP check.** Adding a third tier, for example `STAFF`, now needs three edits and none of them touches tested code: one enum constant in `PatientTier`, one new class `StaffPolicy implements BookingPolicy`, and one entry in the policy map in the Composition Root. `BookingCoordinator`, `AvailabilityQuery` and the two existing policies stay closed.

Figure 2.3 shows the effect of the split. The arrows on the left meet in one class. The arrows on the right do not meet, except that BookingCoordinator owns both the order of the checks and the ID counter.

![Figure 2.3](images/figure-2-3.png)

*Figure 2.3. Change impact map. Before, six kinds of request edit one class. After, each request has one owner.*

### Value objects and enumerations

Figure 2.2 leaves out the small types that travel between the classes. Figure 2.4 shows them.

![Figure 2.4](images/figure-2-4.png)

*Figure 2.4. Value objects and enumerations. All are immutable. Yellow names are new values in Sprint 1.*

## 2.4 Where we stopped abstracting (§5.7)

The team abstracted a point only if it already has two real variants today, or if it crosses a boundary that tests must replace (time, storage, output). Everything else stays concrete.

| **Considered abstraction**                                        | **Decision**  | **Reason**                                                                                                                                                                  |
|-------------------------------------------------------------------|---------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `BookingPolicy` with one class per tier                           | **Built**     | Two real variants exist now (Standard, Priority/Chronic), and CP-1 is the most frequent change request                                                                      |
| `ClinicClock`, `AppointmentStore`, `NotificationSender`           | **Built**     | Each crosses a boundary that tests must control (fixed time, inspectable state, recorded calls)                                                                             |
| Abstract base class `AbstractLimitPolicy` shared by both policies | **Not built** | The two policies are about ten lines each. A base class would couple them and invite subclasses that override half a rule. Revisit if a third policy repeats the same shape |
| `OverlapStrategy` interface for the doctor-conflict rule          | **Not built** | There is one overlap rule for every tier and doctor. A turnover gap (assumption A-5) would change `TimeSlot`, not add a variant                                             |
| Rule engine or rules loaded from a configuration file             | **Not built** | No stakeholder edits rules at runtime; it would hide the rules from the AAA tests                                                                                           |
| Chain of Responsibility for the six checks                        | **Not built** | The order is fixed and short. A plain sequence in `book(...)` is easier to read and to desk-check                                                                           |
| `IdGenerator` interface                                           | **Not built** | One scheme, no external system. Revisit with US-04 (cancellation) or persistence                                                                                            |
| Separate interfaces per doctor or per patient                     | **Not built** | Doctors and patients are sample IDs only (assumption A-2) until US-05                                                                                                       |

## 2.5 Behavioural contract of `BookingPolicy` (§5.4)

    public interface BookingPolicy {
        /** Decides whether a patient of this tier may hold one more appointment of this length. */
        PolicyDecision evaluate(PolicyFacts facts);
    }

    public record PolicyFacts(int activeCount, int durationMinutes) { }

    public enum PolicyDecision { ALLOWED, REJECTED_ACTIVE_LIMIT, REJECTED_DURATION }

| **Contract part**                                     | **Statement**                                                                                                                                                                                                                                                                                                                                                                                            |
|-------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Preconditions** (the caller must guarantee)         | P1: `facts` is not null. P2: `activeCount >= 0` and is counted **before** the new appointment is added (R-7). P3: `durationMinutes >= 1` (guaranteed because only a valid `TimeSlot` can produce it). Nothing else may be required: no referral, no date, no doctor, no storage.                                                                                                                         |
| **Postconditions** (the policy guarantees)            | Q1: returns exactly one of the three `PolicyDecision` values and never null. Q2: returns normally for every input that meets P1–P3; it throws no exception. Q3: checks the active limit first: if `activeCount >= maxActive` it returns `REJECTED_ACTIVE_LIMIT`. Q4: otherwise returns `REJECTED_DURATION` if `durationMinutes < 15` or `durationMinutes > maxMinutes`. Q5: otherwise returns `ALLOWED`. |
| **Invariants** (always true for every implementation) | I1: the policy is immutable; its limits are fixed at construction. I2: `15 <= maxMinutes` and `maxActive >= 1`. I3: `evaluate` is pure: the same facts always give the same decision, and it reads no clock, store or console and changes no shared state.                                                                                                                                               |
| **Limits per implementation**                         | `StandardPatientPolicy`: `maxActive = 2`, `maxMinutes = 30`. `PriorityChronicPatientPolicy`: `maxActive = 4`, `maxMinutes = 60`. Both use the 15-minute minimum (R-3).                                                                                                                                                                                                                                   |

**Why the coordinator can rely on this.** `BookingCoordinator` treats every policy the same way: it builds `PolicyFacts`, calls `evaluate` once and maps the decision to an `OutcomeType`. It has no `instanceof` check and no `try/catch` around the call. If any implementation broke the contract, the coordinator would give a wrong outcome or crash, so the contract is what makes polymorphism safe.

![Figure 2.5](images/figure-2-5.png)

*Figure 2.5. Activity diagram for BookingPolicy.evaluate(facts). Every policy follows this order (Q3 to Q5). Only the two limits differ.*

## 2.6 A concrete LSP violation in our domain and how the contract prevents it (§5.5)

**The tempting subtype.** In Sprint 2 the clinic may ask for a dialysis follow-up tier: "chronic dialysis patients can only book with a nephrology referral, and only before 16:00". A developer could write:

    // VIOLATES LSP — shown as an anti-example, not part of the design
    public final class DialysisFollowUpPolicy implements BookingPolicy {
        private final ReferralRegistry referrals;          // hidden shared state
        public PolicyDecision evaluate(PolicyFacts facts) {
            if (!referrals.hasValidReferral())             // (a) stronger precondition
                throw new IllegalStateException("No referral");          // (b) unexpected exception
            if (LocalDateTime.now().getHour() >= 16)       // (c) hidden clock, not pure
                return null;                                              // (d) breaks Q1
            referrals.markUsed();                          // (e) mutates shared state
            return facts.durationMinutes() <= 45 ? PolicyDecision.ALLOWED
                                                 : PolicyDecision.REJECTED_DURATION;
        }
    }

**What breaks for the client.** `BookingCoordinator` was correct for the two existing policies. With this subtype: (a–b) a request without a referral crashes the booking screen instead of returning a rejection, so the precondition has been **strengthened** beyond P1–P3; (c) the same request is accepted at 10:00 and returns null at 17:00, so AAA tests become time-dependent and invariant I3 is broken; (d) `null` reaches the `switch` that maps decisions and throws `NullPointerException`, so postcondition Q1 is **weakened**; (e) a rejected booking would still use up the referral, a side effect no caller expects. It also skips the active-limit check, so Q3 is broken.

**How the contract prevents it.**

1.  **Written contract.** The Javadoc of `BookingPolicy` states P1–P3, Q1–Q5 and I1–I3. The PR reviewer checklist (Section 5.3) now asks: "does any new policy require more, return less or have side effects?"
2.  **Facts, not lookups.** Anything a tier needs must arrive inside `PolicyFacts`, computed by the coordinator from injected boundaries. If a referral rule is approved, `PolicyFacts` gains a `hasReferral` field filled in by the coordinator, and time is read only through `ClinicClock`.
3.  **Closed decision set.** A new kind of refusal (for example `REJECTED_NO_REFERRAL`) is a change to the contract, not to one subtype. It needs a decision note, a new `OutcomeType`, and a new AAA test in the coordinator suite.
4.  **Contract test every policy must pass.** An abstract AAA test class `BookingPolicyContractTest` runs the same checks against every implementation: no exception and no null for 1–120 minutes and 0–10 active appointments; active limit checked before duration; the same facts given twice return the same decision. `DialysisFollowUpPolicy` fails it on the first case, so it can never be merged into `main`.

![Figure 2.6](images/figure-2-6.png)

*Figure 2.6. The contract and one subtype that breaks it. DialysisFollowUpPolicy compiles, but it is not a valid BookingPolicy.*

![Figure 2.7](images/figure-2-7.png)

*Figure 2.7. Sequence diagram of the LSP violation. The caller and the facts are the same in all three cases, but only the first one keeps the contract.*


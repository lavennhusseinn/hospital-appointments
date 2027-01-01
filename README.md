# Hospital Outpatient Appointment & Consultation Booking System

**SE506 — Object Oriented Development and Agile Practices · University of Kurdistan Hewlêr**
**Project Milestone 1 — Sprint 0 Kickoff** (Assessment 3, Part 1 of 4) · Module Leader: Dr. Polla Abdulhamid Fattah

| | |
|---|---|
| **Selected domain** | Hospital Management: outpatient consultation booking. Receptionists book Standard and Priority/Chronic patients with hospital doctors under tier limits, slot-duration limits and non-overlapping `[start, end)` doctor schedules. This is an equivalent of Domain A. |
| **Team** | Team Zhin & Laven (2 members) |
| **Delivery mode** | Planning, OO modelling and simulated sprint (design only). The optional Java implementation is not selected |
| **Sprint 1 slice** | US-02: Inspect a doctor's availability without creating or modifying appointments |

## Team members

| Name | Sprint 0/1 role |
|---|---|
| Zhin | Modelling lead · Scrum facilitator |
| Laven | Acceptance / test-spec lead · Repository & CI lead |

## Milestone 1 deliverables

| # | Document | Contents |
|---|---|---|
| 1.1 | [01 — Vision & Scope](docs/milestone-1/01-vision-and-scope.md) | Vision statement, scope boundary table, constraints vs assumptions, Decision Notes DN-01 & DN-02 | system context and use cases
| 1.2 | [02 — Initial Domain Model](docs/milestone-1/02-initial-domain-model.md) | Starter smell diagnosis S1–S7, invariants INV-1…9 with owners, Mermaid UML class diagram, valid and conflicting scenario traces | further UML views
| 1.3 | [03 — Backlog & Acceptance](docs/milestone-1/03-backlog-and-acceptance.md) | 3 epics, 6-item ordered backlog, INVEST check, US-02 Story Card (C.2), AQ-01…AQ-05 (C.3), AAA test specification |
| 1.4 | [04 — Wireframes & Plan](docs/milestone-1/04-wireframes-and-plan.md) | Views A, B, C, the sketch walkthrough, capacity-aware Sprint 1 plan (C.6) | UI/UX proposal
| 1.5 | [05 — Team Agreements & DoD](docs/milestone-1/05-team-agreements-and-dod.md) | Definition of Done (C.4), team agreement & Kanban WIP policy (C.7), PR review evidence (C.8), repository gate |
| — | [06 — Walkthrough script](docs/milestone-1/06-walkthrough-script.md) | Speaking order for the in-class walkthrough |


## Domain model (UML class diagram)

The proposed object-oriented design for Sprint 1. Full explanation, invariants and scenario traces are in [02 — Initial Domain Model](docs/milestone-1/02-initial-domain-model.md).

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

## Repository layout

```
README.md
docs/milestone-1/01-vision-and-scope.md
docs/milestone-1/02-initial-domain-model.md
docs/milestone-1/03-backlog-and-acceptance.md
docs/milestone-1/04-wireframes-and-plan.md
docs/milestone-1/05-team-agreements-and-dod.md
docs/milestone-1/06-walkthrough-script.md
scripts/check.sh                  # repository verification gate
.github/workflows/ci.yml          # runs the gate on every push / PR
.github/pull_request_template.md  # C.8 headings for every PR
.gitattributes                    # keeps *.sh in LF line endings
```

`src/` is not included: Java implementation is optional for Milestone 1, and the team chose a design-only delivery.

## Running the check from a fresh checkout

Requirements: Git and Bash (Linux, macOS, Git Bash or WSL on Windows; not PowerShell).

```bash
git clone https://github.com/lavennhusseinn/hospital-appointments-m1
cd hospital-appointments-m1
bash scripts/check.sh
```

The script checks that every required file and heading exists, that the Mermaid diagram is present, and that no `{{placeholder}}` is left. It ends with `All Milestone 1 checks passed.` and exit status 0, or lists each problem and exits with status 1. The same command runs in GitHub Actions on every push and pull request.

**Branch policy:** the Milestone 1 files were committed directly to `main`. From Sprint 1, changes reach `main` only through reviewed pull requests, as a manual policy (branch protection is not enabled). See doc 05 §2.

## Known limitations (Milestone 1)

- Design only: no running booking program yet. The CI gate checks document **structure**, not that the model is correct.
- In-memory, single-coordinator, single-receptionist scope (DN-01). Synthetic patients and doctors only.
- Not a full hospital information system. Wards, billing, pharmacy, lab and EHR are deliberately deferred (doc 01 §2).


## Milestone 2 deliverables

| # | Deliverable | File |
|---|---|---|
| 2.1 | Smells, SRP/OCP/LSP model | [01](docs/milestone-2/01-smells-and-solid-model.md) |
| 2.2 | ISP, DIP, Composition Root | [02](docs/milestone-2/02-interfaces-and-dip.md) |
| 2.3 | Simulated TDD and AAA tests | [03](docs/milestone-2/03-tdd-and-test-doubles.md) |
| 2.4 | Sprint 1 review and retrospective | [04](docs/milestone-2/04-sprint-1-retrospective.md) |
| — | UI/UX design | [05](docs/milestone-2/05-ui-ux-design.md) |


## Milestone 3 deliverables

| # | Deliverable | File |
|---|---|---|
| — | Sprint 2 overview | [00](docs/milestone-3/00-sprint-2-overview.md) |
| 3.1 | Adapter, Decorator, declined pattern | [01](docs/milestone-3/01-adapter-and-creational-patterns.md) |
| 3.2 | Strategy vs State, transition table | [02](docs/milestone-3/02-strategy-and-state-models.md) |
| 3.3 | Four-layer packages, dependency matrix | [03](docs/milestone-3/03-layered-package-architecture.md) |
| 3.4 | ADR-001 | [ADR-001](docs/ADR-001-layered-architecture.md) |
| 3.4 | Sprint 2 review and retrospective | [04](docs/milestone-3/04-sprint-2-retrospective.md) |
| — | UI/UX design | [05](docs/milestone-3/05-ui-ux-design.md) |


## Milestone 4 deliverables

| # | Deliverable | File |
|---|---|---|
| — | Sprint 3 overview, feedback on Milestone 3 | [00](docs/milestone-4/00-sprint-3-overview.md) |
| 4.1 | Legacy characterisation (CH-01 to CH-13), SD-01, seam, refactoring steps | [01](docs/milestone-4/01-legacy-characterisation-and-seam.md) |
| 4.2 | Flow metrics, velocity misuse, CR-01 change impact and footprint | [02](docs/milestone-4/02-flow-metrics-and-change-impact.md) |
| 4.3 | Boundary tests (BT-01 to BT-15), journeys, feature flag, five-stage pipeline | [03](docs/milestone-4/03-boundary-tests-flag-and-cicd.md) |
| 4.3 | ADR-002: approval gate and feature flag | [ADR-002](docs/ADR-002-injected-change-and-flag.md) |
| — | Sprint 3 reviews and retrospective | [04](docs/milestone-4/04-sprint-3-retrospective.md) |
| — | UI/UX design for CR-01 | [05](docs/milestone-4/05-ui-ux-design.md) |

**Checks.** `scripts/check.sh` now also checks the Milestone 4 files, headings, pictures, empty team fields and hidden characters. `scripts/check-layers.sh` forbids every layer from importing `hospital.legacy`, and `scripts/test-check-layers.sh` proves it with LC-08.

**Walkthrough order (about 9 minutes):** legacy seam (01, Figures 2.6 and 2.7) → CR-01 footprint (02, Figure 3.5) → feature flag and journeys (03, Section 4.5) → the five CI stages (03, Figure 4.7) → ADR-002 → Milestone 3 feedback (00, Section 1.6).

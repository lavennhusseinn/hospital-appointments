# 4. Four-Layer Package Architecture & Dependency Matrix

*Specification mapping: Deliverable 3.3 · Textbook Chapter 10 (Sections 10.1 to 10.7)*

## 4.1 Four-layer package allocation (§10.1 to 10.3)

Every class and interface belongs to exactly one of four packages. The Composition Root, HospitalBookingApp, sits in the root package above them: it is the only class that may see all four, and it contains no rules (Milestone 2, Section 3.5).

| **Package**               | **Responsibility**                                                           | **Classes and interfaces**                                                                                                                                                    |
|---------------------------|------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| hospital.ui               | Reads input, shows results and messages. No rules                            | ConsoleView                                                                                                                                                                   |
| hospital.application      | One class per use case. Orders the steps, calls ports, returns result values | BookingCoordinator (US-01) · AvailabilityQuery (US-02) · PatientAppointmentsQuery (US-03, new) · AppointmentLifecycleService (US-04, new)                                     |
| hospital.domain.model     | Entities and value objects                                                   | Appointment · TimeSlot · Patient · PatientTier · BookingRequest · BookingOutcome · OutcomeType · AvailabilityResult · ConfirmationMessage · PatientLookup · LookupStatus      |
| hospital.domain.policy    | Tier rules (Strategy)                                                        | BookingPolicy · StandardPatientPolicy · PriorityChronicPatientPolicy · PolicyFacts · PolicyDecision                                                                           |
| hospital.domain.lifecycle | Appointment states (State)                                                   | AppointmentState · ConfirmedState · CheckedInState · TerminalState · CompletedState · CancelledState · NoShowState · AppointmentStatus · TransitionResult · TransitionOutcome |
| hospital.domain.port      | Interfaces the domain owns and the infrastructure implements                 | ClinicClock · NotificationSender · NotificationException · AppointmentReader · PatientAppointmentReader · AppointmentStore · PatientDirectory                                 |
| hospital.infrastructure   | Adapters to time, memory, console and the registry                           | SystemClinicClock · InMemoryAppointmentStore · ConsoleNotificationSender · LegacyPatientRegistryAdapter · AuditingPatientDirectory · AuditLog · ConsoleAuditLog · AuditEntry  |
| hospital (root)           | Composition Root only                                                        | HospitalBookingApp                                                                                                                                                            |

**Why BookingCoordinator is in application, not domain.** It reads the clock, calls the registry, writes the store and sends a message: it coordinates. The rules it applies live in the domain (TimeSlot.overlaps, the policies, the states). This answers the question "where does the logic live?": in the domain; the application decides only the order.

![Figure 4.1](images/figure-4-1.png)

*Figure 4.1. The four layers. Arrows show allowed dependencies. Infrastructure points into the domain because it implements the domain's ports (DIP).*

![Figure 4.2](images/figure-4-2.png)

*Figure 4.2. UML package dependency diagram with every class inside its owning package. Yellow classes are new in Sprint 2. The domain has no outgoing arrow.*

![Figure 4.3](images/figure-4-3.png)

*Figure 4.3. Component view of the layers: application classes require ports; infrastructure adapters provide them.*

![Figure 4.4](images/figure-4-4.png)

*Figure 4.4. Sequence diagram of US-03 across the layers. The query sees only the narrow PatientAppointmentReader port.*

## 4.2 Permitted-Dependency Matrix (§10.4)

| **from ↓ may import →**   | **ui**    | **application** | **domain**                                                     | **infrastructure** |
|---------------------------|-----------|-----------------|----------------------------------------------------------------|--------------------|
| ui                        | —         | allowed         | allowed: result values only (OutcomeType, AppointmentStatus …); never domain.port or domain.policy | forbidden          |
| application               | forbidden | —               | allowed                                                        | forbidden          |
| domain                    | forbidden | forbidden       | — (only java.\* and its own sub-packages)                      | forbidden          |
| infrastructure            | forbidden | forbidden       | allowed (to implement ports)                                   | —                  |
| root (HospitalBookingApp) | allowed   | allowed         | allowed                                                        | allowed            |

![Figure 4.5](images/figure-4-5.png)

*Figure 4.5. The same matrix as a picture. Six of the twelve cross-package directions are forbidden.*

**The two most important rows.** The domain imports nothing outside itself, so business rules can be tested without a console, a clock or a registry. The application never imports infrastructure, so a database or an SMS gateway replaces an adapter without editing a use case.

## 4.3 Package principles (§10.5)

| **Principle**                 | **What it says**                                        | **How our packages follow it**                                                                                                                                                     |
|-------------------------------|---------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| REP Reuse/Release Equivalence | What is reused together is released together            | domain is the reusable unit: a second front end (web) would reuse domain and application as they are. Infrastructure adapters are released with the deployment, not with the rules |
| CCP Common Closure            | Classes that change for the same reason belong together | domain.policy changes for CP-1 (tiers); domain.lifecycle for CP-8 (stages); infrastructure for CP-2, CP-3, CP-7 (storage, channel, audit). A tier change touches one package       |
| CRP Common Reuse              | Do not force users to depend on what they do not use    | domain.port is split from domain.model, and the readers are split from the store (ISP at package level). The US-03 query depends on one interface                                  |
| ADP Acyclic Dependencies      | No cycles between packages                              | All arrows in Figure 4.2 point towards the domain. Infrastructure → domain and application → domain never meet in a cycle. The check script fails on any reverse import            |
| SDP Stable Dependencies       | Depend in the direction of stability                    | domain has I = 0 (nothing it depends on). ui and infrastructure have I = 1. Every arrow goes from a less stable to a more stable package                                           |
| SAP Stable Abstractions       | A stable package should be abstract                     | domain.port is stable and 86% abstract (6 of 7 types). domain.model is stable but concrete; see the note below                                                                     |

| **Package**    | **Ca (in)** | **Ce (out)** | **I = Ce/(Ca+Ce)** | **A = abstract/all** | **D = \|A + I − 1\|** |
|----------------|-------------|--------------|--------------------|----------------------|-----------------------|
| ui             | 0           | 2            | 1.00               | 0 / 1 = 0.00         | 0.00                  |
| application    | 1           | 1            | 0.50               | 0 / 4 = 0.00         | 0.50                  |
| domain (all)   | 3           | 0            | 0.00               | 9 / 33 = 0.27        | 0.73                  |
| domain.port    | 3           | 0            | 0.00               | 6 / 7 = 0.86         | 0.14                  |
| infrastructure | 0           | 1            | 1.00               | 1 / 8 = 0.13         | 0.13                  |

![Figure 4.6](images/figure-4-6.png)

*Figure 4.6. Packages against the main sequence. The root package is left out because nothing depends on it.*

**Honest note on domain.model (D = 0.73).** It sits near the zone of pain: stable and concrete. That zone hurts when stable concrete code must change often. Our concrete domain types are value objects and enumerations, which change rarely; the rules that do change (tier limits, lifecycle stages) are behind BookingPolicy and AppointmentState. We accept the distance and record it, rather than add interfaces that nothing needs (Milestone 2, Section 2.4).

## 4.4 Automated check for forbidden imports (§10.4)

The check gate from Milestone 1 (scripts/check.sh, GitHub Actions) gets a second script. It reads every import line in each package and fails the build when an import breaks the matrix. While the project is design-only, src/ is absent and the script reports "no source yet" and passes; the same script protects the code if the optional Java is written later.

```bash
#!/usr/bin/env bash
# scripts/check-layers.sh : fails when an import breaks the Permitted-Dependency Matrix
# Usage: bash scripts/check-layers.sh [root]   (default root: src/main/java/hospital)
set -u
ROOT="${1:-src/main/java/hospital}"
[ -d "$ROOT" ] || { echo "check-layers: no source yet (design-only), skipped"; exit 0; }
declare -A FORBID=(
  [ui]="hospital.infrastructure hospital.domain.port hospital.domain.policy"
  [application]="hospital.ui hospital.infrastructure"
  [domain]="hospital.ui hospital.application hospital.infrastructure"
  [infrastructure]="hospital.ui hospital.application"
)
fail=0
for layer in ui application domain infrastructure; do
  for bad in ${FORBID[$layer]}; do
    while IFS= read -r hit; do
      echo "FORBIDDEN  $layer -> ${bad#hospital.}   $hit"; fail=$((fail+1))
    done < <(grep -rnE "^import (static )?${bad//./\\.}\." "$ROOT/$layer" 2>/dev/null)
  done
done
echo "check-layers: $fail forbidden import(s)"
[ "$fail" -eq 0 ]
```

In `.github/workflows/ci.yml` (renamed from `ci` in pull request 5) the job runs three steps: `bash scripts/check.sh`, `bash scripts/check-layers.sh`, and `bash scripts/test-check-layers.sh`. The last one runs LC-01 to LC-07 against the fixtures, so every pull request also proves that the layer check can fail. A red result blocks the merge. The script takes an optional folder, which the fixture tests use; with no argument it checks `src/main/java/hospital`.

![Figure 4.7](images/figure-4-7.png)

*Figure 4.7. Activity diagram of check-layers.sh.*

| **ID** | **Arrange**                                                                               | **Act**             | **Assert**                                                      |
|--------|-------------------------------------------------------------------------------------------|---------------------|-----------------------------------------------------------------|
| LC-01  | no src/ folder                                                                            | run check-layers.sh | exit 0; prints "skipped"                                        |
| LC-02  | fixture: domain/Appointment.java imports hospital.infrastructure.InMemoryAppointmentStore | run                 | exit 1; prints "domain -\> infrastructure" with file and line   |
| LC-03  | fixture: application/BookingCoordinator.java imports hospital.ui.ConsoleView              | run                 | exit 1; "application -\> ui"                                    |
| LC-04  | fixture: infrastructure adapter imports hospital.domain.port.PatientDirectory             | run                 | exit 0 (allowed by the matrix)                                  |
| LC-05  | fixture: ui imports hospital.domain.model.OutcomeType                                     | run                 | exit 0 (allowed: result value)                                  |
| LC-06  | fixture with two forbidden imports                                                        | run                 | exit 1; count = 2 (every break is reported, not only the first) |
| LC-07  | fixture: ui/ConsoleView.java imports hospital.domain.port.AppointmentStore                  | run                 | exit 1; "ui -> domain.port" (a screen goes through the application layer) |

> The fixtures are small files kept under scripts/fixtures/ and used only to prove that the gate can fail. This closes the Milestone 1 and 2 action "prove that the gate can fail".

## 4.5 Deployment view

![Figure 4.8](images/figure-4-8.png)

*Figure 4.8. Deployment diagram. Still one process on one computer (DN-01). The registry runs on a Hospital IT server and is reached through its client library.*

## 4.6 Entities, value objects and the Repository contract (§10.6, 10.7)

| **Type**                                                                                                         | **Kind**                      | **Why**                                                                                                                                                                                  |
|------------------------------------------------------------------------------------------------------------------|-------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Appointment                                                                                                      | Entity                        | Has an identity (A1) that stays the same while its state changes. Two appointments with the same slot and patient are still different if their IDs differ. equals() compares the ID only |
| TimeSlot                                                                                                         | Value object                  | Defined only by start and end. Immutable. Two equal slots are interchangeable                                                                                                            |
| Patient                                                                                                          | Value object                  | A snapshot of the registry record (ID and tier) for one request. The registry, not our system, owns the patient's identity and history                                                   |
| BookingRequest, BookingOutcome, PatientLookup, TransitionResult, PolicyFacts, ConfirmationMessage                | Value objects                 | Carry data between classes. Immutable, compared by value                                                                                                                                 |
| PatientTier, OutcomeType, PolicyDecision, AvailabilityResult, LookupStatus, AppointmentStatus, TransitionOutcome | Enumerations                  | Fixed sets of values                                                                                                                                                                     |
| AuditEntry                                                                                                       | Value object (infrastructure) | One line of the audit log                                                                                                                                                                |

![Figure 4.9](images/figure-4-9.png)

*Figure 4.9. Entities, value objects and enumerations of the Sprint 2 model.*

**The Repository contract.** AppointmentStore is our Repository. It is owned by hospital.domain.port, extends the two narrow readers, and is implemented by InMemoryAppointmentStore. The name is kept from Milestone 2 so that all earlier tests and diagrams stay valid.

| **Operation**             | **Contract**                                                                                                                                           | **Used by**                           |
|---------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------|
| forDoctor(doctorId)       | Unmodifiable copy of the doctor's active appointments, possibly empty, never null (changed in Sprint 2: active only, R-13)                             | AvailabilityQuery, BookingCoordinator |
| activeFor(patientId)      | Unmodifiable copy of the patient's active appointments, never null (new, from PatientAppointmentReader)                                                | PatientAppointmentsQuery              |
| countActiveFor(patientId) | Number of CONFIRMED and CHECKED_IN appointments of the patient                                                                                         | BookingCoordinator (R-7)              |
| add(appointment)          | Stores a new appointment. Rejects a duplicate ID. Checks no business rule                                                                              | BookingCoordinator                    |
| findById(id)              | The appointment with this ID, or empty. Never null (new)                                                                                               | AppointmentLifecycleService           |
| save(appointment)         | Records the current state of an appointment that already exists. In memory this keeps the same object; a database adapter would write the status (new) | AppointmentLifecycleService           |
| all()                     | Unmodifiable copy of every appointment in any state                                                                                                    | tests, ConsoleView today's list       |

![Figure 4.10](images/figure-4-10.png)

*Figure 4.10. The Repository and its narrow readers. Each client receives the smallest interface it needs.*

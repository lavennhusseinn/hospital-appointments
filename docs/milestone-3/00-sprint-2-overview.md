# 1. Introduction

## 1.1 Purpose of this report

This is the team's Milestone 3 report for SE506 Object Oriented Development and Agile Practices. It covers Sprint 2 (Weeks 7 to 9) and continues the Milestone 1 and Milestone 2 reports. Milestone 1 set the vision, the first domain model and the backlog. Milestone 2 split the starter monolith into SOLID classes and specified 20 AAA tests. Milestone 3 moves from single classes to **design patterns** and a **four-layer package architecture**.

The team still works in the design-only mode. The specification says that programming is optional, so this report contains no Java. Patterns are shown as UML, contracts and translations as tables, and tests as Arrange, Act, Assert (AAA) specifications. There is one exception: the specification asks for an automated or scripted check of package imports, so Section 4.4 gives the short shell script that the check gate will run.

Every class name, rule number and test number from Milestones 1 and 2 keeps its meaning. New items continue the numbering: rules R-11 to R-17, decision note DN-03, and test groups AD, BK, DC, ST and LC.

## 1.2 Sprint 2 in one page

| **Item**            | **Detail**                                                                                                                                                                                                          |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Project             | Hospital Outpatient Appointment & Consultation Booking System (unchanged since Milestone 1)                                                                                                                         |
| Stories in Sprint 2 | US-05 Reject unknown patient IDs (now through the hospital's patient registry) · US-04 Cancel an appointment, as part of the full appointment lifecycle · US-03 List a patient's active appointments                |
| New rules           | R-11 to R-17: the tier comes from the registry, registry failures are safe, only Confirmed and Checked-in appointments are active, and the lifecycle rules for cancel, check-in, complete and no-show (Section 1.5) |
| Patterns            | Adapter for the Legacy Patient Registry · Decorator for auditing registry lookups · Strategy for tier policies (already built in Milestone 2, now named) · State for the appointment lifecycle                      |
| Architecture        | Four packages: ui, application, domain, infrastructure. A Permitted-Dependency Matrix and a check script enforce the direction. ADR-001 records the decision                                                        |
| Still out of scope  | Database (DN-01), SMS gateway, login, doctor working hours (A-3), several receptionists at once                                                                                                                     |

![Figure 1.1](images/figure-1-1.png)

*Figure 1.1. Use case diagram for Sprint 2. Yellow use cases are new. The Legacy Patient Registry is a secondary actor: it is another system, not a person.*

![Figure 1.2](images/figure-1-2.png)

*Figure 1.2. How Milestone 3 continues the first two milestones.*

## 1.3 Team members

| **Name** | **Sprint 2 role**                                                                                          |
|----------|------------------------------------------------------------------------------------------------------------|
| Zhin     | Modelling lead · Scrum facilitator · author of the pattern models and ADR-001                              |
| Laven    | Acceptance / test-spec lead · Repository & CI lead · author of the test specifications and the layer check |

Repository: [<u>https://github.com/lavennhusseinn/hospital-appointments</u>](https://github.com/lavennhusseinn/hospital-appointments)

## 1.4 How this report maps to the specification

| **Deliverable**                                  | **Section** | **Repository file**                                    | **Textbook**                      |
|--------------------------------------------------|-------------|--------------------------------------------------------|-----------------------------------|
| 3.1 Adapter and creational / structural patterns | Section 2   | docs/milestone-3/01-adapter-and-creational-patterns.md | Chapter 8                         |
| 3.2 Strategy and State models                    | Section 3   | docs/milestone-3/02-strategy-and-state-models.md       | Chapter 9                         |
| 3.3 Four-layer packages and dependency matrix    | Section 4   | docs/milestone-3/03-layered-package-architecture.md    | Chapter 10.1–10.7                 |
| 3.4 ADR-001                                      | Section 5   | docs/ADR-001-layered-architecture.md                   | Chapter 10.8, Template C.5        |
| 3.4 PR reviews and retrospective                 | Section 6   | docs/milestone-3/04-sprint-2-retrospective.md          | Chapter 10.9, Templates C.8, C.12 |
| UI/UX for the Sprint 2 stories                   | Section 7   | In this report only                                    | Chapter 4.2                       |

## 1.5 Rules and sample data

All data is constructed. Patients: P1 (Standard), P2 (Priority/Chronic), P3 (a broken registry record) and P9 (not in the registry). Doctors: D1 and D2. The consultation date is 2026-12-15. Every slot is \[start, end): the start is included and the end is not. Rules R-1 to R-10 are unchanged from Milestone 2.

| **ID**      | **Rule**                                                                                                                                                                                                       | **Status** |
|-------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------|
| R-1 to R-10 | Period, minimum length, tier limits, no overlap, counting, read-only enquiry, no past start, one confirmation (Milestone 2, Section 1.5)                                                                       | Unchanged  |
| R-11        | The patient's tier comes from the hospital's patient registry through PatientDirectory. The caller gives only the patient ID                                                                                   | New        |
| R-12        | Unknown patient → REJECTED_UNKNOWN_PATIENT. Unusable record → REJECTED_PATIENT_RECORD_INVALID. Registry not answering → REJECTED_DIRECTORY_UNAVAILABLE. In all three, nothing is stored and no message is sent | New        |
| R-13        | Only CONFIRMED and CHECKED_IN appointments are active. Only active appointments count for R-4, R-5 and R-7, and only they block a doctor's slot (R-6)                                                          | New        |
| R-14        | An appointment can be cancelled only while CONFIRMED and only before its start (now \< start)                                                                                                                  | New        |
| R-15        | Check-in is allowed only while CONFIRMED, from 30 minutes before the start until the end (start − 30 min ≤ now \< end)                                                                                         | New        |
| R-16        | Complete is allowed only from CHECKED_IN. No-show is allowed only from CONFIRMED and only at or after the end                                                                                                  | New        |
| R-17        | COMPLETED, CANCELLED and NO_SHOW are final. A rejected operation never changes the state. There is no public setStatus                                                                                         | New        |

**New order of the checks in book(...).** (1) period, (2) past date, (3) patient lookup, (4) tier policy, (5) doctor conflict. If all pass: (6) store, (7) one confirmation. The two cheap local checks come before the registry call, so a wrong request is refused without asking another system, and it is still refused when the registry is down.

## 1.6 What changed since Milestone 2

| **Milestone 2**                                  | **Milestone 3**                                                                                                       | **Reason**                                                                                              |
|--------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------|
| BookingRequest carries a Patient with its tier   | BookingRequest carries only patientId. The tier comes from PatientDirectory (R-11)                                    | Milestone 2 limitation: "Nothing checks that a patient really belongs to that tier" (Section 1.7 there) |
| Appointment is immutable and always active (A-1) | Appointment is an entity with a State. Its slot and IDs never change; only its state changes, through four operations | US-04 needs cancel; the lifecycle in Milestone 1 Figure 3.14 is now designed                            |
| AppointmentStore: countActiveFor, all, add       | Adds findById and save. Counts and overlap use active appointments only (R-13)                                        | The lifecycle service must load and save one appointment                                                |
| AppointmentReader is the only narrow reader      | New PatientAppointmentReader.activeFor(patientId) for US-03                                                           | ISP: the US-03 query needs one read operation, not the whole store                                      |
| All classes in one package                       | Four layers plus a root package for the Composition Root                                                              | Chapter 10. The direction of DIP is now checked by a script                                             |
| Assumptions A-1, A-2                             | A-1 retired (the state model replaces it). A-2 replaced by R-11                                                       | The decisions that were open in Milestone 1 are now made                                                |

## 1.7 Known limitations of this milestone

- Design only. The AAA tests are specifications traced on the UML model. No program was run.

- The Legacy Patient Registry and its reply format are constructed for this project. A real hospital system would give its own format; only the adapter would change.

- Appointments are still kept in memory (DN-01). The Repository contract in Section 4.6 is ready for a database, but none is built.

- Some Sprint 2 records can only come from the team: actual hours, pull request links and the retrospective meeting. They are marked in yellow and listed in Appendix B.

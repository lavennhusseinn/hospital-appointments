# 1. Introduction: Sprint 3 Overview

## 1.1 Purpose of this report

This is the team’s Milestone 4 report for SE506 Object Oriented Development and Agile Practices. It covers Sprint 3 (Weeks 10 to 12) and continues the Milestone 1, 2 and 3 reports. Milestone 3 gave the system four layers, a registry adapter and an appointment lifecycle. Milestone 4 asks three questions. Can we change old code that has no tests without breaking it? What do our own records say about how we work? Can the design take a real requirement change, CR-01, by adding new parts beside the old ones?

The team still works in the design-only mode, so this report contains no Java. Tests are written as Arrange, Act, Assert (AAA) specifications, and the pipeline is a design. Every diagram and every screen is drawn with native Word shapes, so each one can be edited in Word. The two charts of repository data (Figures 3.1 and 3.3) are pictures.

Names and numbers from the earlier reports keep their meaning. New items continue the numbering: rules R-18 to R-23, change pressures CP-9 and CP-10, smells SM-7 to SM-12, decision notes DN-04 and DN-05, assumptions A-9 to A-11, and ADR-002.

## 1.2 Sprint 3 in one page

| **Item**           | **Detail**                                                                                                                                                                                                          |
|--------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Project            | Hospital Outpatient Appointment & Consultation Booking System, our version of Domain A (Clinic Appointment System)                                                                                                  |
| Change request     | CR-01: a third patient category, External Referral Patients (REFERRAL). At most 1 active appointment of up to 30 minutes, and only with an active, non-expired approval for that patient, doctor specialty and date |
| New boundary       | A file-based Referral Approval Register (TSV), written by the Referral Office and only read by our system                                                                                                           |
| Rollout            | Feature flag referral.booking.enabled, OFF by default                                                                                                                                                               |
| Legacy work        | LegacyClinicBillingReport is pinned by 13 characterisation tests, gets one seam and a 7-step refactoring plan. One suspected defect is logged, SD-01                                                                |
| Flow metrics       | Computed from the 14 real pull requests in the team repository (9 up to Milestone 2, 5 for Milestone 3). Median cycle time 10 minutes, mean 1.4 days. Section 3.2 explains the gap                                  |
| Main design result | 6 existing types change by a few lines, 41 stay untouched, 15 are added. BookingPolicy and its contract do not change                                                                                               |
| Still out of scope | Database (DN-01), login, a screen to manage approvals, several receptionists at once, any real deployment                                                                                                           |

![Figure 1.1](images/figure-1-1.png)

*Figure 1.1. Use case diagram for Sprint 3. Yellow parts are new. The Referral Office and Clinic IT never use the booking screen: one supplies a file, the other sets one value.*

![Figure 1.2](images/figure-1-2.png)

*Figure 1.2. How Milestone 4 continues the first three milestones. Each row keeps what the row above it built.*

## 1.3 Team members

| **Name** | **Sprint 3 role**                                                                                                                             |
|----------|-----------------------------------------------------------------------------------------------------------------------------------------------|
| Zhin     | Modelling lead · Scrum facilitator · author of the refactoring plan, the CR-01 model and ADR-002                                              |
| Laven    | Acceptance / test-spec lead · Repository & CI lead · author of the characterisation, boundary and journey tests, the metrics and the pipeline |

Repository: https://github.com/lavennhusseinn/hospital-appointments.

## 1.4 How this report maps to the specification

| **Deliverable**                                     | **Section** | **Repository file**                                     | **Textbook**             |
|-----------------------------------------------------|-------------|---------------------------------------------------------|--------------------------|
| 4.1 Legacy characterisation, seam, refactoring plan | Section 2   | [docs/milestone-4/01-legacy-characterisation-and-seam.md](01-legacy-characterisation-and-seam.md) | Chapter 11               |
| 4.2 Flow metrics and change impact of CR-01         | Section 3   | [docs/milestone-4/02-flow-metrics-and-change-impact.md](02-flow-metrics-and-change-impact.md)   | Chapter 12, Figure 14.1  |
| 4.3 Boundary tests, flag, journeys, pipeline        | Section 4   | [docs/milestone-4/03-boundary-tests-flag-and-cicd.md](03-boundary-tests-flag-and-cicd.md)     | Chapter 13               |
| 4.3 ADR-002                                         | Section 5   | [docs/ADR-002-injected-change-and-flag.md](../ADR-002-injected-change-and-flag.md)                | Chapter 13, Template C.5 |
| Reviews and Sprint 3 retrospective                  | Section 6   | [docs/milestone-4/04-sprint-3-retrospective.md](04-sprint-3-retrospective.md)           | Templates C.8, C.12      |
| UI/UX design for CR-01                              | Section 7   | [docs/milestone-4/05-ui-ux-design.md](05-ui-ux-design.md)                     | Chapter 4.2              |

## 1.5 Rules and sample data

All data is constructed. The consultation date is 2026-12-15 and the clinic clock shows 2026-12-14 08:00, unless a test says otherwise. Rules R-1 to R-17 are unchanged.

| **ID** | **Rule**                                                                                                                                                                                                 | **Status** |
|--------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------|
| R-18   | Referral patient: at most 1 active appointment, 15 to 30 minutes long                                                                                                                                    | New        |
| R-19   | A referral booking needs an approval record for the same patient and the specialty of the chosen doctor. The consultation date lies in the approval window; the first and the last day are both included | New        |
| R-20   | The approval must be usable at the moment of booking: its status is APPROVED and now() is before expiresAt                                                                                               | New        |
| R-21   | If the register is missing, unreadable or has one broken line, no referral booking is made (fail closed). Standard and Priority/Chronic bookings go on                                                   | New        |
| R-22   | While the flag is OFF, a referral request is refused before the tier policy and before the register is read. The other tiers never depend on the flag                                                    | New        |
| R-23   | Switching the flag OFF changes no stored appointment. An existing referral appointment can still be cancelled, checked in and completed                                                                  | New        |

**Sample patients. Doctor D1 is in Cardiology and D2 in Dermatology**

| **Patient** | **Registry reply**     | **Tier**                   | **Approval in the sample register**                                            |
|-------------|------------------------|----------------------------|--------------------------------------------------------------------------------|
| P1, P2      | OK\|P1\|01, OK\|P2\|02 | Standard, Priority/Chronic | None needed                                                                    |
| P6          | OK\|P6\|04             | Referral                   | AP-101: Cardiology, 10 to 20 December 2026, APPROVED, expires 2026-12-18 17:00 |
| P7          | OK\|P7\|04             | Referral                   | No record                                                                      |
| P8          | OK\|P8\|04             | Referral                   | AP-105: Cardiology, same window, APPROVED, expired 2026-12-13 17:00            |
| P10         | OK\|P10\|04            | Referral                   | AP-106: Cardiology, same window, REVOKED                                       |

Why code 04? Milestone 3 reserved registry code 03 for staff. Referral therefore gets the next free code, and code 03 stays invalid as before (AD-11).

**New order of the checks in book(...).** (1) period, (2) past date, (3) patient lookup, **(4) tier open**, (5) tier policy, **(6) approval**, (7) doctor conflict. If all pass: (8) store, (9) one confirmation. Check 4 comes before check 5, so nobody corrects a duration and only then learns that referral booking is off. Check 6 comes after check 5, so a request that breaks a simple limit never opens the file.

## 1.6 What changed since Milestone 3

| **Milestone 3**                                  | **Milestone 4**                                                                           | **Reason**                                                                                                                                                                                        |
|--------------------------------------------------|-------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Two tiers                                        | Three tiers: REFERRAL is added to PatientTier                                             | CR-01                                                                                                                                                                                             |
| Five checks in book(...)                         | Seven checks. Checks 4 and 6 ask ReferralApprovalGate                                     | R-19 to R-22                                                                                                                                                                                      |
| A doctor is only an ID                           | DoctorDirectory gives the specialty of a doctor                                           | CR-01 compares the approval with the doctor specialty (DN-04)                                                                                                                                     |
| The registry is reached through a client library | HttpPatientRegistryClient puts the same one-method contract over HTTP                     | The specification asks for timeout and 503 tests on a real client                                                                                                                                 |
| Packages ui, application, domain, infrastructure | The same four, with the same dependency matrix. legacy is an isolated package beside them | The billing report is old code. Nothing may import it. check-layers.sh gets one more rule, and test LC-08 proves it: a fixture in which application imports hospital.legacy must give exit code 1 |

Two change pressures are new. **CP-9**, Referral Office: new approval rules or a new file format. They land in ApprovalRecord and FileApprovalRegister. **CP-10**, Clinic IT: switch a feature on or off without a restart. It lands in FileReferralFlag.

**Feedback on Milestone 3.** Dr. Polla gave no written points on Milestone 3 (or Milestone 2). He told the team that the work so far is good and that it should continue. There was therefore nothing to correct, and Milestone 4 builds on the Milestone 3 design as merged in pull requests 10 to 14, without changing it.

## 1.7 Known limitations of this milestone

- Design only. No Java was written and no test was run. Expected report texts in Section 2 were worked out from the described rules.
- **No starter file for LegacyClinicBillingReport was provided.** Section 2.1 describes a version that we constructed from the specification, and the characterisation tests pin that version.
- The five-stage pipeline is a design. The workflow that runs in the repository today checks the documents and the layer rule (Section 4.6); stages 2 to 5 need code.
- The approval register and its format are constructed. A real Referral Office would give its own format, and only FileApprovalRegister would change.
- Appointments are still kept in memory (DN-01).
- The Milestone 3 files were merged on 1 January 2027 (pull requests 10 to 14). The records that only the team can add after the Milestone 4 pull requests (review links, hours, retrospective) are filled in [04-sprint-3-retrospective.md](04-sprint-3-retrospective.md).

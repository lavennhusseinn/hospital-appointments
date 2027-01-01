# 5. ADR-002: Separate Approval Gate and Feature Flag for CR-01

*Specification mapping: Deliverable 4.3 · Textbook Chapter 13 · Template C.5 · Repository file docs/ADR-002-injected-change-and-flag.md*

| **Field** | **Record**                                                                                                                                                               |
|-----------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Title     | ADR-002: Check referral approvals in a separate gate behind a port, and release it with one feature flag                                                                 |
| Status    | Accepted on 1 January 2027: reviewed by Laven and merged in [pull request #18](https://github.com/lavennhusseinn/hospital-appointments/pull/18) |
| Date      | 1 January 2027 (Sprint 3)                                                                                                 |
| Deciders  | Zhin (modelling lead), Laven (repository and CI lead)                                                                                                                    |
| Related   | [ADR-001](ADR-001-layered-architecture.md) (four layers), DN-01, DN-03, DN-04 and DN-05 ([02-flow-metrics-and-change-impact.md](milestone-4/02-flow-metrics-and-change-impact.md)), [Milestone 2 Section 2.6](milestone-2/01-smells-and-solid-model.md), rules R-18 to R-23                                                                           |

## 5.1 Context

- CR-01 adds a tier whose permission depends on a file that another office writes. The file can be missing, out of date or broken.
- BookingPolicy is pure, and three policies share its contract. The coordinator and 23 state tests rely on classes that read no file.
- The change arrives in Week 11 and must be presented in Week 12. Standard and Priority/Chronic bookings must not change at all.
- Appointments are in memory (DN-01). A rollback that needs a restart would delete them.

## 5.2 Decision

The limits of referral patients are one more BookingPolicy. The approval is checked by ReferralApprovalGate in the application layer. The gate asks three ports that the domain owns: ReferralFlag, DoctorDirectory and ApprovalRegister. The register is read by one adapter, FileApprovalRegister, which trusts the whole file or none of it. The flag referral.booking.enabled is OFF by default, is read at each referral request, and is asked before the policy and the register. If anything is unclear, the booking is refused and nothing is stored.

## 5.3 Alternatives considered

| **Option**                                    | **Why it was not chosen**                                                                                                           |
|-----------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------|
| A. Approval inside ReferralPatientPolicy      | It needs the file and the clock. It breaks P1 to P3 and I3, and every caller would have to treat this policy in a special way (LSP) |
| B. Approval inside BookingCoordinator         | The use case would know tabs and dates. An application class that reads a file breaks the dependency matrix of ADR-001              |
| C. Approval inside the registry adapter       | A patient without approval would look “unknown”, which is false. The adapter also does not know the doctor or the date              |
| Variant of A: hasReferral in PolicyFacts (Milestone 2 idea) | A yes/no value cannot say “not readable”. All policies would carry a field that only one of them needs                              |
| Variant of D: no flag, release by new version | Every rollback would be a redeployment and a restart, and so a loss of appointments                                                 |
| Variant of D: a flag in the environment or read at start-up | Simple, but it also needs a restart                                                                                                 |

![Figure 5.1](milestone-4/images/figure-5-1.png)

*Figure 5.1. The four options of ADR-002. Green is the chosen one, option D: the gate behind three ports, released with a flag read at each booking (Section 5.2). The three variants in the table are smaller changes of A and D and are not drawn.*

## 5.4 Consequences

| **Benefits**                                                                         | **Costs**                                                                                            |
|--------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|
| BookingPolicy, the lifecycle and 41 types stay untouched, and their tests stay valid | 15 new types to read for one rule                                                                    |
| The rule can be tested with a fake register, and the file with real files            | Two calls to the gate in book(...) must stay in the right order. RB-02 and RB-03 protect it          |
| If the Referral Office offers a web service later, one adapter is replaced           | The flag is a second path through the code until it is retired                                       |
| A rollback takes one edit and loses no data                                          | Anybody who can edit clinic.properties can switch the feature. Access to that folder must be limited |
| A broken file never leads to a wrong booking                                         | A broken file stops all referral bookings, even for patients whose line is correct (DN-05)           |

## 5.5 Validation and review

- Planned checks: CT-1 to CT-4 for the new policy, RG-01 to RG-14, RB-01 to RB-07, BT-01 to BT-15 and J-01 to J-04.
- check-layers.sh shows that application does not import FileApprovalRegister.
- Walkthrough: trace P7 through Figure 3.8 in [02-flow-metrics-and-change-impact.md](milestone-4/02-flow-metrics-and-change-impact.md) and point to the place where the file is read.
- Review: Laven, 1 January 2027, in pull request #18. The finding and its fix are recorded in [04-sprint-3-retrospective.md](milestone-4/04-sprint-3-retrospective.md)

## 5.6 Revisit triggers

- The Referral Office offers a live service, or approvals change more than once an hour.
- A fourth tier also needs an external permission. Then the gate may become an interface with one class per tier.
- A database replaces the memory store (DN-01). Then the flag may be read at start-up.
- The flag is still in the code 60 days after the release.

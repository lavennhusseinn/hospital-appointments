# 5. ADR-001: Four-Layer Dependency Architecture

*Specification mapping: Deliverable 3.4 · Textbook Chapter 10.8 · Template C.5 · Repository file docs/ADR-001-layered-architecture.md*

| **Field** | **Record**                                                                                                                                                           |
|-----------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Title     | ADR-001: Organise the system into four layers (ui, application, domain, infrastructure) with dependencies pointing to the domain                                     |
| Status    | Accepted on 1 January 2027: reviewed by Laven and merged in pull request #13 |
| Date      | 1 January 2027 (Sprint 2)                                                                                             |
| Deciders  | Zhin (modelling lead), Laven (repository and CI lead)                                                                                                                |
| Related   | DN-01 (in-memory storage), Milestone 2 Sections 3.1 to 3.5 ([02-interfaces-and-dip.md](milestone-2/02-interfaces-and-dip.md)), Milestone 3 Section 4 ([03-layered-package-architecture.md](milestone-3/03-layered-package-architecture.md))                                                    |

## 5.1 Context

- After Milestone 2 the system has about 20 types; Sprint 2 adds about 20 more (adapter, decorator, states, queries). All of them sit in one package.

- Milestone 2 inverted the dependencies on paper: the domain owns ClinicClock, AppointmentStore and NotificationSender. Nothing in the repository stops a domain class from importing an adapter or System.out, so the inversion can be lost by one careless import.

- Two changes are likely: a database instead of memory (DN-01 trigger) and a web or mobile front end (Milestone 1 UI/UX proposal). Each should change one part of the system.

- The team has two people and a design-only mode. Any structure must be cheap to explain, draw and check.

## 5.2 Decision

We organise all classes into four packages, **ui**, **application**, **domain** and **infrastructure**, plus a root package that holds only the Composition Root. Dependencies follow the Permitted-Dependency Matrix in [Section 4.2](milestone-3/03-layered-package-architecture.md#42-permitted-dependency-matrix-104): ui → application → domain, and infrastructure → domain. The ui may read domain result values only, never domain ports or policies. The domain depends on nothing outside itself and owns every port. The direction is enforced by scripts/check-layers.sh in the check gate and by a reviewer checklist item.

## 5.3 Alternatives considered

| **Option**                                          | **Description**                                                                | **Why not chosen**                                                                                                                                 |
|-----------------------------------------------------|--------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| A. Stay in one flat package                         | Keep all types together and rely on discipline                                 | Nothing stops domain → infrastructure imports. The Milestone 2 DIP design would depend on memory alone                                             |
| B. Package by feature                               | booking, lifecycle and registry packages, each with its own model and adapters | Appointment, TimeSlot and the store are shared by all features, so they would be copied or would create cycles between features                    |
| C. Four layers + root (chosen)                      | [Section 4](milestone-3/03-layered-package-architecture.md)                            | —                                                                                                                                                  |
| D. Full hexagonal with one build module per adapter | Separate Gradle modules for domain, each adapter and the app                   | Strongest isolation, but four build files and a module graph for a two-person, design-only project. Packages give the same direction with a script |

![Figure 5.1](milestone-3/images/figure-5-1.png)

*Figure 5.1. The four options considered. Green: chosen.*

## 5.4 Consequences

| **Benefits**                                                                                                            | **Costs**                                                                                         |
|-------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------|
| The domain can be traced and tested with no console, clock or registry (all 23 ST tests and the policy tests need none) | More packages and imports to explain; every new class needs a decided home                        |
| Replacing memory with a database touches infrastructure and the root only                                               | The root package is an exception to "four packages" and must be explained                         |
| The check script turns a design rule into a red build, so the rule survives new team members                            | The script checks import lines only; reflection or a fully qualified name in code would escape it |
| Package metrics ([Section 4.3](milestone-3/03-layered-package-architecture.md#43-package-principles-105)) give a shared language for review                                                         | domain.model sits near the zone of pain (D = 0.73), accepted and recorded                         |

## 5.5 Verification

- scripts/check-layers.sh runs in GitHub Actions on every pull request; tests LC-01 to LC-07 prove it passes and fails as intended.

- Reviewer checklist item (Section 6.3.3 in milestone-3/04-sprint-2-retrospective.md, added in Step 5): "Does any new import break the matrix? Does every new class appear in Figure 4.2?"

- Walkthrough: trace US-03 through Figure 4.4 in [03-layered-package-architecture.md](milestone-3/03-layered-package-architecture.md) and show that no arrow points away from the domain.

## 5.6 Revisit triggers

- A second front end (web or mobile) is started: review whether ui should split into ui.console and ui.web.

- A database adapter is added (DN-01 trigger): review whether infrastructure should split into persistence and integration.

- The check script misses a real break twice: replace it with a test library such as ArchUnit once code exists.

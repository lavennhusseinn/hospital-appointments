[02-interfaces-and-dip.md](https://github.com/user-attachments/files/36283685/02-interfaces-and-dip.md)
<!-- SE506 Milestone 2 · Deliverable 2.2 · Section 3 of the Milestone 2 report (Zhin and Laven) -->

# 3. Deliverable 2.2: Interface Segregation, Dependency Inversion & Composition Root

*Specification mapping: Deliverable 2.2 · Textbook Chapter 6 (§6.1–6.4 ISP and DIP, §6.3 failure policy, §6.5 Composition Root)*

The domain classes depend on four narrow interfaces that the domain itself owns: `NotificationSender`, `ClinicClock`, `AppointmentReader` and `AppointmentStore`. Each interface contains only the methods its client actually calls, and all concrete classes are created in one place, `HospitalBookingApp`.

## 3.1 Client-owned narrow interfaces (§6.1–6.4)

"Client-owned" means the interface lives in the domain package `hospital.booking` next to the class that uses it, and is named after what that class needs, not after the technology behind it. The adapters (`InMemoryAppointmentStore`, `ConsoleNotificationSender`, `SystemClinicClock`) live in `hospital.booking.adapters` and depend on the domain, never the other way round.

    // (1) Notification / audit output — used only by BookingCoordinator
    public interface NotificationSender {
        /** One attempt to tell the patient a booking is confirmed.
         *  @throws NotificationException if the message could not be handed over. */
        void sendConfirmation(ConfirmationMessage message) throws NotificationException;
    }
    public record ConfirmationMessage(String appointmentId, String patientId, String doctorId,
                                      LocalDate date, LocalTime start, LocalTime end) { }

    // (2) Time source — used only by BookingCoordinator
    public interface ClinicClock {
        /** Current local date-time at the hospital (Asia/Baghdad), minute precision. */
        LocalDateTime now();
    }

    // (3) State storage — split by client
    public interface AppointmentReader {            // used by AvailabilityQuery AND BookingCoordinator
        List<Appointment> forDoctor(String doctorId);       // unmodifiable snapshot
    }
    public interface AppointmentStore extends AppointmentReader {   // used only by BookingCoordinator
        int countActiveFor(String patientId);
        List<Appointment> all();                            // unmodifiable snapshot, for appointments()
        void add(Appointment appointment);
    }

| **Interface**        | **Client**           | **Methods the client calls**                | **Sprint 1 adapter**                                                    | **Test double (Section 4.5)**           |
|----------------------|----------------------|---------------------------------------------|-------------------------------------------------------------------------|-----------------------------------------|
| `NotificationSender` | `BookingCoordinator` | `sendConfirmation`                          | `ConsoleNotificationSender` (prints a patient-facing confirmation line) | Spy, mock, fault double                 |
| `ClinicClock`        | `BookingCoordinator` | `now`                                       | `SystemClinicClock(ZoneId.of("Asia/Baghdad"))`                          | Stub (`FixedClinicClock`), strict dummy |
| `AppointmentReader`  | `AvailabilityQuery`  | `forDoctor`                                 | `InMemoryAppointmentStore`                                              | Fake                                    |
| `AppointmentStore`   | `BookingCoordinator` | `forDoctor`, `countActiveFor`, `all`, `add` | `InMemoryAppointmentStore`                                              | Fake                                    |

**Why the store is split in two.** `AvailabilityQuery` receives only an `AppointmentReader`, which has no `add` method. The read-only rule R-8 / INV-9 is therefore enforced by the compiler, not only by a test: the query class cannot change stored appointments even by mistake. This is ISP used to protect an invariant.

![Figure 3.1](images/figure-3-1.png)

*Figure 3.1. Component diagram of the boundaries. A half circle is required by the client. A full circle is provided by an adapter.*

## 3.2 The fat interface we rejected

A tempting design is one "hospital services" gateway that every class receives:

    // REJECTED — fat interface
    public interface HospitalServices {
        void sendSms(String phone, String text);
        void sendEmail(String address, String subject, String body);
        void printAppointmentSlip(Appointment a);
        void writeAuditLog(String event);
        LocalDateTime currentTime();
        PatientRecord loadPatientRecord(String patientId);
        void saveAppointment(Appointment a);
        void deleteAppointment(String appointmentId);
        List<Appointment> findAppointments(String doctorId);
        Invoice createInvoice(String patientId, BigDecimal amount);
    }

| **Problem**                                   | **Effect on our design**                                                                                                                                                                                              |
|-----------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Clients depend on methods they never call** | `AvailabilityQuery` uses 1 of 10 methods but can call `saveAppointment` and `deleteAppointment`, so INV-9 is only a promise                                                                                           |
| **Unrelated change forces rework**            | Adding a billing field to `createInvoice` changes the type that `BookingCoordinator` depends on, although booking has nothing to do with billing                                                                      |
| **Test doubles become expensive**             | Every stub, fake and spy must implement all 10 methods, most as `throw new UnsupportedOperationException()`. A test for the past-date rule must build an object that also pretends to print slips and create invoices |
| **Technology leaks into the domain**          | `sendSms(phone, text)` makes the coordinator decide the channel and format the text (CP-3, CP-5); `NotificationSender.sendConfirmation(message)` passes facts and lets the adapter choose channel and wording         |
| **Unclear failure policy**                    | Ten methods with different failure modes and no declared exceptions; the coordinator cannot state what happens when "the services" fail                                                                               |

![Figure 3.2](images/figure-3-2.png)

*Figure 3.2. Fat interface compared with narrow interfaces. Grey methods are never called by either client of the fat interface.*

## 3.3 Dependency Inversion summary (§6.4)

- **High-level policy** (`BookingCoordinator`, `AvailabilityQuery`, `BookingPolicy`) depends only on abstractions in its own package.
- **Low-level details** (`InMemoryAppointmentStore`, `ConsoleNotificationSender`, `SystemClinicClock`) implement those abstractions.
- **Constructor injection only.** Every collaborator is a `private final` field set in the constructor, checked with `Objects.requireNonNull`. There are no setters, no service locator and no static `getInstance()`.
- **No** `new` **for collaborators inside domain classes.** Domain classes create only value objects (`TimeSlot`, `Appointment`, `BookingOutcome`, `ConfirmationMessage`).

![Figure 3.3](images/figure-3-3.png)

*Figure 3.3. Package diagram. Both dependency arrows point to the domain package, which owns the interfaces.*

## 3.4 Failure policy when notification fails after confirmation (§6.3)

The booking is the critical fact and the confirmation is a courtesy, so a notification failure never undoes a stored booking.

| **Question**                    | **Decision**                                                                                                                                                                                |
|---------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| When is the notification sent?  | Only after the appointment has been added to the store and its ID assigned (step 6 of the check order). Never for rejected bookings or for availability enquiries (R-10).                   |
| How many attempts?              | **Exactly one.** No hidden retries, no loop, no sleep. Retrying is a policy decision for a future adapter (for example an SMS gateway with its own queue), not for the coordinator.         |
| Does the booking stay stored?   | **Yes.** The appointment stays in the store, its ID is used, and the doctor's slot stays occupied. No rollback.                                                                             |
| Which failures are handled?     | Only the declared checked `NotificationException`. Any other exception (for example `NullPointerException`) is a programming error and propagates, so it is not hidden.                     |
| What does the caller receive?   | `BookingOutcome` with type `CONFIRMED_NOTIFICATION_FAILED`, the appointment ID, and the reason text from the exception. `outcome.isConfirmed()` returns `true`.                             |
| What does the receptionist see? | `ConsoleView` prints: "Booked A1 for P1 with D1, 2026-12-15 09:00–09:30. The confirmation could not be sent: tell the patient directly."                                                    |
| Why not roll back?              | The receptionist is talking to the patient when booking, so they can confirm verbally. Rolling back would release a slot the patient believes is theirs, and a later booking could take it. |

    // inside BookingCoordinator.book(...) — after all checks passed
    Appointment appointment = new Appointment(nextId(), request.patient().id(), request.doctorId(), slot);
    store.add(appointment);                                   // (5) commit first
    try {
        notifier.sendConfirmation(ConfirmationMessage.of(appointment));   // (6) one attempt
        return BookingOutcome.confirmed(appointment.id());
    } catch (NotificationException e) {
        return BookingOutcome.confirmedNotificationFailed(appointment.id(), e.getMessage());
    }

![Figure 3.4](images/figure-3-4.png)

*Figure 3.4. Sequence diagram for the failure policy. The appointment is stored before the single notification attempt, so a failure cannot remove it.*

![Figure 3.5](images/figure-3-5.png)

*Figure 3.5. State machine for one booking request. A failed notification leads to a different final result, but never back to “not stored”.*

## 3.5 Composition Root specification (§6.5)

All objects are assembled once, in `HospitalBookingApp.main`. This is the only class that knows the concrete adapters and the only place where the policy map is built.

    public final class HospitalBookingApp {
        public static void main(String[] args) {
            // 1. Boundaries (adapters)
            ClinicClock clock = new SystemClinicClock(ZoneId.of("Asia/Baghdad"));
            InMemoryAppointmentStore store = new InMemoryAppointmentStore();          // DN-01
            NotificationSender notifier = new ConsoleNotificationSender(System.out);

            // 2. Policy map — one entry per PatientTier (OCP extension point)
            Map<PatientTier, BookingPolicy> policies = new EnumMap<>(PatientTier.class);
            policies.put(PatientTier.STANDARD, new StandardPatientPolicy());
            policies.put(PatientTier.PRIORITY_CHRONIC, new PriorityChronicPatientPolicy());

            // 3. Domain services — constructor injection only
            BookingCoordinator booking = new BookingCoordinator(store, policies, clock, notifier);
            AvailabilityQuery availability = new AvailabilityQuery(store);   // seen as AppointmentReader

            // 4. User interface
            ConsoleView view = new ConsoleView(booking, availability, SampleData.patients(),
                                               new Scanner(System.in), System.out);
            view.run();
        }
    }

**Fail-fast checks in constructors.** `BookingCoordinator` copies the map with `Map.copyOf` and throws `IllegalArgumentException` at start-up if any `PatientTier` value has no policy. A missing policy is found when the program starts, not when the first Priority patient arrives.

**One shared store instance.** The same `InMemoryAppointmentStore` object is passed to both services, so an enquiry sees every appointment the coordinator has stored. If the store were created twice, US-02 would always answer `AVAILABLE`; the wiring diagram below makes this visible.

```mermaid
flowchart TB
    subgraph root["HospitalBookingApp.main(): Composition Root"]
        view["<u>view : ConsoleView</u>"]
        booking["<u>booking : BookingCoordinator</u><br/>new (store, policies, clock, notifier)"]
        availability["<u>availability : AvailabilityQuery</u><br/>new (store), seen as AppointmentReader"]
        policies["<u>policies</u><br/>EnumMap, tier to policy"]
        clock["<u>clock</u><br/>SystemClinicClock, Asia/Baghdad"]
        notifier["<u>notifier</u><br/>ConsoleNotificationSender, prints to System.out"]
        store["<u>store</u><br/>InMemoryAppointmentStore, one shared instance"]
        std["<u>std</u><br/>StandardPatientPolicy"]
        pri["<u>pri</u><br/>PriorityChronicPatientPolicy"]
    end
    view --> booking
    view --> availability
    booking -->|policies| policies
    booking -->|clock| clock
    booking -->|notifier| notifier
    booking -->|store| store
    availability -->|reader| store
    policies -->|STANDARD| std
    policies -->|PRIORITY_CHRONIC| pri
    style store fill:#dbe9f7,stroke:#1f5fa8,stroke-width:2px,color:#000
```

Figure 3.1. UML object diagram of the running system (underlined names are objects). The policy map holds one policy object per `PatientTier` key. Every arrow is a constructor argument. Blue: the single InMemoryAppointmentStore shared by booking (as AppointmentStore) and availability (as AppointmentReader).

**Swapping an adapter.** When the DN-01 revisit trigger fires, only line `store = …` changes, for example to `new JdbcAppointmentStore(dataSource)`. When an SMS gateway is connected, only `notifier = …` changes. No domain class and no test of the domain is edited.

![Figure 3.6](images/figure-3-6.png)

*Figure 3.6. Object diagram of the wired system. Every link is a constructor argument. The one store object is shared by both services.*

![Figure 3.7](images/figure-3-7.png)

*Figure 3.7. Sequence diagram for start-up. A missing policy is found before the first patient arrives.*

## 3.6 Further views of the same design

The figures below look at the Sprint 1 design from other angles. They add no class and no rule. Together with the other figures they cover all fourteen UML diagram types.

| **Figure**                   | **Diagram type**         | **Question it answers**                        |
|------------------------------|--------------------------|------------------------------------------------|
| 1.1                          | UML use case             | What can the receptionist do in Sprint 1?      |
| 2.1, 2.2, 2.4, 2.6, 3.2, 4.8 | UML class                | Which types exist, and who depends on whom?    |
| 2.5, 4.1, 4.7                | UML activity             | In what order do the steps run?                |
| 2.7, 3.4, 3.7, 4.5, 5.3      | UML sequence             | Who calls whom, and when?                      |
| 3.1                          | UML component            | Which interfaces does each part need or offer? |
| 3.3                          | UML package              | Which way do the dependencies point?           |
| 3.5                          | UML state machine        | What can happen to one request?                |
| 3.6, 4.6                     | UML object               | Which objects exist, and how are they linked?  |
| 3.8                          | UML composite structure  | What is inside the coordinator?                |
| 3.9                          | UML communication        | Which objects are linked during a booking?     |
| 3.10, 4.3                    | UML timing               | How do time boundaries change the answer?      |
| 3.11                         | UML deployment           | Where would the design run?                    |
| 3.12                         | UML profile              | What do our stereotypes mean?                  |
| 6.2                          | UML interaction overview | How do enquiry and booking fit together?       |
| 3.13                         | Data flow (not UML)      | Which step reads or writes stored data?        |

**Composite structure diagram.** Each step reaches only the port it needs.

![Figure 3.8](images/figure-3-8.png)

*Figure 3.8. Composite structure diagram. The inside of BookingCoordinator: one incoming port, four outgoing ports and one private counter.*

**Communication diagram.** The policy is asked for a decision only after the store has counted the active appointments.

![Figure 3.9](images/figure-3-9.png)

*Figure 3.9. Communication diagram for one confirmed booking (P1 with D1, 09:00 to 09:30). The numbers give the order.*

**Timing diagram.** It shows the boundary of rule R-9 for one requested start.

![Figure 3.10](images/figure-3-10.png)

*Figure 3.10. Timing diagram for R-9. A request for a 10:00 start changes from allowed to refused one minute after 10:00.*

**Deployment diagram.** Constraint C-4 is unchanged: one process on one computer.

![Figure 3.11](images/figure-3-11.png)

*Figure 3.11. Deployment diagram. One process on one computer. The dashed nodes are only possible replacements for two adapters.*

**Profile diagram.** «interface» and «enumeration» are standard UML words. «stub», «fake», «spy», «dummy» and «fault double» in Figure 4.8 are kinds of «test double».

![Figure 3.12](images/figure-3-12.png)

*Figure 3.12. Profile diagram. The stereotypes used in this report. «adapter» and «test double» are new.*

**Data flow diagram.** It shows what moves between the steps, not which class does the work.

![Figure 3.13](images/figure-3-13.png)

*Figure 3.13. Data flow diagram, level 2, for “Book consultation”. It opens process 3 of the Milestone 1 data flow diagram. Only process 4 writes to the store.*

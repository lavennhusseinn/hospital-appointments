# 2. Creational & Structural Patterns: Adapter and Object Creation

*Specification mapping: Deliverable 3.1 · Textbook Chapter 8 (Sections 8.2 to 8.7)*

## 2.1 The legacy system we must use (§8.5)

Hospital IT keeps every patient in an old **Legacy Patient Registry**. We cannot change it. Its client library offers one method, query(patientNo), which returns one line of text and may throw. The format below is the contract we design against.

| **Reply or event**          | **Meaning in the registry**                                                         |
|-----------------------------|-------------------------------------------------------------------------------------|
| OK\|P1\|01                  | Patient P1 exists. Category code 01 = Standard                                      |
| OK\|P2\|02                  | Patient P2 exists. Category code 02 = Priority/Chronic                              |
| OK\|P3\|07 or OK\|P3\|      | Patient exists, but the category code is unknown or empty (an old or broken record) |
| NF\|P9                      | No patient with this number                                                         |
| RegistryTimeoutException    | No reply within the client's 2-second timeout                                       |
| RegistryConnectionException | The registry server cannot be reached                                               |

Our domain must never see these strings or exceptions. A booking rule should read "Standard patient", not "code 01". This is the job of an **Adapter**: it makes an interface that the client does not like look like the interface the client needs.

## 2.2 Adapter model

The domain owns a narrow port, **PatientDirectory**, named after what the coordinator needs. The adapter in the infrastructure package realises it and is the only class that knows the legacy format. The answer is a value object, **PatientLookup**, not an exception. This follows decision note DN-02 from Milestone 1: an expected failure is a result value.

![Figure 2.1](images/figure-2-1.png)

*Figure 2.1. Class diagram of the Adapter. Green: domain port. Grey: our adapter. Orange: the external provider contract we cannot change. Yellow: new value types.*

![Figure 2.2](images/figure-2-2.png)

*Figure 2.2. Component view of the same Adapter across the layers. The arrow from the adapter to the port points into the domain (Dependency Inversion).*

## 2.3 Adapter Translation & Failure Contract Table

The table is complete: every reply and every failure has exactly one translation. The adapter makes **one attempt**. It has no retry, no waiting loop and no cache, so the coordinator always gets an answer within the client's timeout.

| **\#** | **Case required by §8.5**  | **What the registry gives**                               | **Adapter returns**                 | **Booking outcome**             | **Test**            |
|--------|----------------------------|-----------------------------------------------------------|-------------------------------------|---------------------------------|---------------------|
| 1      | Valid category code        | OK\|P1\|01                                                | found(P1, STANDARD)                 | booking continues to the policy | AD-01               |
| 1      | Valid category code        | OK\|P2\|02                                                | found(P2, PRIORITY_CHRONIC)         | booking continues               | AD-02               |
| 2      | Unknown actor record       | NF\|P9                                                    | unknown("P9")                       | REJECTED_UNKNOWN_PATIENT        | AD-03               |
| 3      | Unrecognised category code | OK\|P3\|07, or 03 (staff, no tier yet)                    | invalid("unknown category code 07") | REJECTED_PATIENT_RECORD_INVALID | AD-04, AD-11        |
| 3      | Corrupted record           | OK\|P3\| (empty code), \###, null, wrong number of fields | invalid("malformed reply")          | REJECTED_PATIENT_RECORD_INVALID | AD-05, AD-07, AD-08 |
| 3      | Corrupted record           | OK\|P5\|01 when P1 was asked                              | invalid("ID mismatch")              | REJECTED_PATIENT_RECORD_INVALID | AD-06               |
| 4      | Provider outage / timeout  | RegistryTimeoutException after 2 s                        | unavailable("registry timeout")     | REJECTED_DIRECTORY_UNAVAILABLE  | AD-09               |
| 4      | Provider outage            | RegistryConnectionException                               | unavailable("registry unreachable") | REJECTED_DIRECTORY_UNAVAILABLE  | AD-10               |

**Rules of the adapter.** (a) It never throws to its caller; the two declared exceptions become unavailable, and any other exception is a programming error that is not hidden. (b) It never guesses a tier: an unknown code is invalid, even if it looks close to a known one. (c) It trims nothing and corrects nothing, so a broken record is reported, not repaired. (d) Code 03 (staff) is invalid **today**. If the clinic adds a STAFF tier (the OCP example in Milestone 2, Section 2.3), one entry is added to CODES and one policy class is added. No other class changes.

![Figure 2.3](images/figure-2-3.png)

*Figure 2.3. Activity diagram of the translation inside LegacyPatientRegistryAdapter.lookup(id). Every path ends in exactly one PatientLookup.*

![Figure 2.4](images/figure-2-4.png)

*Figure 2.4. Sequence diagram: a booking that uses the registry (P1 with D1, 09:00 to 09:30). The coordinator talks only to the port.*

![Figure 2.5](images/figure-2-5.png)

*Figure 2.5. Sequence diagram: the registry times out. One attempt, no store change and no message. The receptionist sees a clear next step.*

**Why the booking fails safe (DN-03).** When the registry does not answer, the coordinator cannot know the tier, so it cannot apply R-4 or R-5. Guessing "Standard" could refuse a Priority/Chronic patient wrongly; guessing "Priority" could let a Standard patient exceed the limit. The booking is therefore refused with a clear message, and nothing is stored.

| **DN-03**          | **Refuse a booking when the patient registry does not answer**                                                                                                       |
|--------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Choice             | Return REJECTED_DIRECTORY_UNAVAILABLE. No cache of earlier lookups and no default tier                                                                               |
| Rationale          | The tier decides the limits. A wrong guess breaks R-4 or R-5 silently, while a refusal is visible and can be repeated a minute later                                 |
| Current limitation | During an outage no booking is possible. Availability checks (US-02) still work, because they need no patient                                                        |
| Revisit trigger    | If outages happen more than once a week, or the clinic asks for booking during outages, revisit with a short-lived cache of FOUND results (with its own expiry rule) |

![Figure 2.6](images/figure-2-6.png)

*Figure 2.6. Activity diagram of BookingCoordinator.book(request) in Sprint 2. Check 3 is new; check 5 now looks only at active appointments (R-13).*

## 2.4 Additional pattern: Decorator for auditing registry lookups (§8.6)

**The pressure.** Hospital IT asks for a record of every registry lookup and its result, so that outages and broken records can be traced (change pressure **CP-7**, Hospital IT, new in Sprint 2). The coordinator should not change for this, and the adapter should not mix translation with logging (SRP).

**The pattern.** A **Decorator** implements the same interface as the object it wraps and adds behaviour before and after the call. AuditingPatientDirectory implements PatientDirectory, holds an inner PatientDirectory, and writes two audit entries around each call. The coordinator still sees only PatientDirectory.

![Figure 2.7](images/figure-2-7.png)

*Figure 2.7. Class diagram of the Decorator. The coordinator cannot tell whether it holds the plain adapter, the decorated adapter or the test fake.*

| **Step** | **Exact wrapper execution order**                   | **Guarantee**                                                                                 |
|----------|-----------------------------------------------------|-----------------------------------------------------------------------------------------------|
| 1        | record("lookup P1 started", clock.now())            | Written before the call, so a call that hangs is still visible                                |
| 2        | result = inner.lookup("P1")                         | Called exactly once. No retry, no change to the argument                                      |
| 3        | record("lookup P1 " + result.status(), clock.now()) | FOUND, UNKNOWN_PATIENT, INVALID_RECORD or DIRECTORY_UNAVAILABLE                               |
| 4        | return result                                       | The same object, unchanged. The decorator never turns a failure into a success or the reverse |

AuditLog.record is declared not to throw: a full disk must never block a booking. If the audit console fails, the entry is lost and the booking continues. This is the price of keeping auditing outside the booking rules.

![Figure 2.8](images/figure-2-8.png)

*Figure 2.8. Sequence diagram of the decorator: before-entry, inner call, after-entry, return.*

**Why the decorator wraps the adapter and not the legacy client.** If it wrapped LegacyPatientRegistry directly, the log would hold raw codes like OK\|P3\|07 and Java exceptions. Wrapping the port gives entries in domain words ("INVALID_RECORD"), which Hospital IT asked for. The order is fixed in one place, the Composition Root:

![Figure 2.9](images/figure-2-9.png)

*Figure 2.9. Object diagram of the wired chain: booking → audit → legacy adapter → registry. Every link is a constructor argument.*

## 2.5 Declined patterns (§8.7)

We name the pattern we declined first, then the others we considered.

| **Pattern**                                                    | **Decision** | **Reason**                                                                                                                                                                                                                                                                                                                  |
|----------------------------------------------------------------|--------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Abstract Factory for families of adapters (production vs test) | Declined     | We have four ports and one production family. A factory interface with two implementations would add three types to save a few new calls. Tests already pass doubles straight into the constructor (Milestone 2, Section 4.5). Revisit if a second real family appears, such as a database family next to the in-memory one |
| IoC container (for example Spring)                             | Declined     | The Composition Root creates about ten objects in one method. A container would hide the wiring that Figure 2.9 makes visible, and it adds a framework to a design-only project                                                                                                                                             |
| Builder for BookingRequest                                     | Declined     | Four required fields and no optional ones. A constructor that checks them is clearer                                                                                                                                                                                                                                        |
| Singleton for the store                                        | Declined     | The one shared store is created once in the root and passed to both services. A global would make tests share data                                                                                                                                                                                                          |
| Factory Method for policies                                    | Not needed   | The policy map is filled once in the root (Milestone 2, Section 3.5). A factory would repeat that map                                                                                                                                                                                                                       |

![Figure 2.10](images/figure-2-10.png)

*Figure 2.10. The declined Abstract Factory (grey) next to the plain constructor injection we use.*

## 2.6 AAA test specifications for the Adapter, the coordinator and the Decorator

Common Arrange: a ScriptedLegacyRegistry test double that returns a configured reply or throws a configured exception, and counts its calls. The adapter under test is real.

| **ID** | **Arrange**                                                   | **Act**                              | **Assert**                                                                       |
|--------|---------------------------------------------------------------|--------------------------------------|----------------------------------------------------------------------------------|
| AD-01  | registry replies OK\|P1\|01                                   | lookup("P1")                         | FOUND; tier STANDARD; 1 call                                                     |
| AD-02  | replies OK\|P2\|02                                            | lookup("P2")                         | FOUND; PRIORITY_CHRONIC                                                          |
| AD-03  | replies NF\|P9                                                | lookup("P9")                         | UNKNOWN_PATIENT; patient empty                                                   |
| AD-04  | replies OK\|P3\|07                                            | lookup("P3")                         | INVALID_RECORD; reason names code 07                                             |
| AD-05  | replies OK\|P3\|                                              | lookup("P3")                         | INVALID_RECORD (empty code)                                                      |
| AD-06  | replies OK\|P5\|01                                            | lookup("P1")                         | INVALID_RECORD (ID mismatch); no Patient P5 is created                           |
| AD-07  | replies \###                                                  | lookup("P1")                         | INVALID_RECORD (malformed)                                                       |
| AD-08  | replies null                                                  | lookup("P1")                         | INVALID_RECORD; no NullPointerException                                          |
| AD-09  | throws RegistryTimeoutException                               | lookup("P1")                         | DIRECTORY_UNAVAILABLE; exactly 1 call (no retry)                                 |
| AD-10  | throws RegistryConnectionException                            | lookup("P1")                         | DIRECTORY_UNAVAILABLE; exactly 1 call                                            |
| AD-11  | replies OK\|P4\|03 (staff)                                    | lookup("P4")                         | INVALID_RECORD until a STAFF tier exists                                         |
| BK-01  | FakePatientDirectory without P9; empty store; RecordingSender | book(P9, D1, 09:00–09:30)            | REJECTED_UNKNOWN_PATIENT; store unchanged; 0 messages                            |
| BK-02  | directory answers unavailable                                 | book(P1, D1, 09:00–09:30)            | REJECTED_DIRECTORY_UNAVAILABLE; store unchanged; 0 messages; policy never called |
| BK-03  | directory spy, set to unavailable                             | book(P1, D1, 10:00–09:30) (reversed) | INVALID_PERIOD; directory called 0 times (check order)                           |
| BK-04  | clock 10:00; directory spy                                    | book(P1, D1, 09:00–09:30)            | REJECTED_PAST_DATE; directory called 0 times                                     |
| BK-05  | directory: P3 invalid                                         | book(P3, D1, 09:00–09:30)            | REJECTED_PATIENT_RECORD_INVALID; reason shown; 0 messages                        |
| DC-01  | inner fake answers FOUND; RecordingAuditLog                   | audit.lookup("P1")                   | Log = \["started", "FOUND"\] in this order; result is the same object            |
| DC-02  | inner fake answers unavailable                                | audit.lookup("P1")                   | Log = \["started", "DIRECTORY_UNAVAILABLE"\]; result unchanged; no exception     |
| DC-03  | inner fake; AuditLog that loses entries                       | audit.lookup("P1")                   | Result still returned (audit failure never blocks a booking)                     |

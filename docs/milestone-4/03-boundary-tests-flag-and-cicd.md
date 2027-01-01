# 4. Boundary Contract Tests, Feature Flag & CI/CD Pipeline

*Specification mapping: Deliverable 4.3 · Textbook Chapter 13 (Sections 13.1 to 13.9)*

## 4.1 Risks at the two boundaries (§13.1)

A boundary is a place where we stop controlling the answer. Unit tests cannot see it, because they replace it with a fake. We therefore use three kinds of test and give each one its own question.

| **Kind**   | **Question**                                       | **Real parts**                            | **Cannot show**                                                    |
|------------|----------------------------------------------------|-------------------------------------------|--------------------------------------------------------------------|
| Unit       | Is our rule right?                                 | Gate, policies, coordinator               | That the file or the network behaves as our fake does              |
| Boundary   | Does our adapter survive what the other side does? | Adapter, parser, file system, HTTP client | That the real Referral Office or Hospital IT sends the same format |
| End-to-end | Are the parts joined, and is the flag really read? | The whole program                         | Every small case. We keep only four journeys                       |

![Figure 4.1](images/figure-4-1.png)

*Figure 4.1. Component diagram of the two boundaries and what each kind of test covers. Orange parts are outside our control.*

## 4.2 Contracts of the two boundaries (§13.2)

**The approval register** is a UTF-8 text file with tab-separated columns. Line 1 is the header. Column order is fixed.

| **Column**           | **Meaning**                                                    | **Valid value**                           |
|----------------------|----------------------------------------------------------------|-------------------------------------------|
| approvalId           | Unique in the file                                             | Not empty, for example AP-101             |
| patientId            | The patient in the hospital registry                           | Not empty                                 |
| specialty            | Specialty the patient was referred to                          | Not empty, for example CARDIOLOGY         |
| windowFrom, windowTo | First and last allowed consultation day, both included         | Dates as 2026-12-10. From is not after To |
| status               | Decision of the Referral Office                                | APPROVED or REVOKED, nothing else         |
| expiresAt            | From this moment the approval cannot be used for a new booking | Date and time as 2026-12-18T17:00         |

**Failure contract: one attempt, no retry, no cache, no guess**

| **What the other side does**                                   | **What our adapter returns**                                                  | **Booking outcome**                       |
|----------------------------------------------------------------|-------------------------------------------------------------------------------|-------------------------------------------|
| Register readable, no fitting record                           | readable, with the records of this patient (perhaps none)                     | REJECTED\_NO\_VALID\_APPROVAL             |
| File missing, locked, wrong header, broken line, same ID twice | not readable, with the reason. Never an exception, never a part of the file   | REJECTED\_APPROVAL\_REGISTER\_UNAVAILABLE |
| Registry answers 200 with one line                             | The line goes to LegacyPatientRegistryAdapter, translated as in Milestone 3   | As in Milestone 3                         |
| Registry answers 503 or any other status                       | RegistryConnectionException, then unavailable                                 | REJECTED\_DIRECTORY\_UNAVAILABLE          |
| No complete answer within 2 seconds                            | RegistryTimeoutException, then unavailable. The limit covers headers and body | REJECTED\_DIRECTORY\_UNAVAILABLE          |

“No approval” and “not readable” are never mixed. The first is an answer. The second means that we do not know.

## 4.3 Boundary contract test suite (§13.2)

BT-01 to BT-10 write a real file into a temporary folder and read it with the real FileApprovalRegister. BT-11 to BT-14 use the real HttpPatientRegistryClient against a small local server that the test starts. BT-15 reads a real flag file.

| **ID** | **Arrange**                                                                          | **Act**                               | **Assert**                                                                        |
|--------|--------------------------------------------------------------------------------------|---------------------------------------|-----------------------------------------------------------------------------------|
| BT-01  | Valid file with AP-101                                                               | recordsFor("P6")                      | Readable, 1 record, all seven values equal to the file                            |
| BT-02  | AP-105 has expired                                                                   | recordsFor("P8"), then the real gate  | Readable, 1 record. The gate says NO\_VALID\_APPROVAL                             |
| BT-03  | AP-106 is REVOKED                                                                    | recordsFor("P10"), then the real gate | Readable, 1 record. The gate says NO\_VALID\_APPROVAL                             |
| BT-04  | No file at this path                                                                 | recordsFor("P6")                      | Not readable, “file not found”. No exception, and no new empty file               |
| BT-05  | Line 2 is the good AP-101, line 4 has 5 columns                                      | recordsFor("P6")                      | Not readable, the reason names line 4. AP-101 is not returned (DN-05)             |
| BT-06  | a\) date 2026-13-40 b) status OK c) From after To                                    | recordsFor("P6")                      | Not readable for all three, the reason names the column                           |
| BT-07  | a\) empty file b) columns in another order c) header only                            | recordsFor("P6")                      | a\) and b) not readable c) readable, no record                                    |
| BT-08  | AP-101 twice, once APPROVED and once REVOKED                                         | recordsFor("P6")                      | Not readable, “duplicate AP-101”                                                  |
| BT-09  | a\) Windows line ends b) a file that is not UTF-8                                    | recordsFor("P6")                      | a\) same result as BT-01 b) not readable                                          |
| BT-10  | The file is replaced between two calls: AP-101 becomes REVOKED                       | recordsFor("P6") twice                | First APPROVED, then REVOKED. There is no cache                                   |
| BT-11  | Server answers 503                                                                   | lookup("P1")                          | DIRECTORY\_UNAVAILABLE. The server counted exactly 1 request                      |
| BT-12  | Server sends the headers, then holds the body                                        | lookup("P1")                          | DIRECTORY\_UNAVAILABLE after about 2 seconds, not later than 3. Exactly 1 request |
| BT-13  | Server answers 200 with a) OK\|P1\|01 b) OK\|P6\|04 c) NF\|P9 d) OK\|P4\|03 | lookup of each patient | a\) FOUND, STANDARD b) FOUND, REFERRAL c) UNKNOWN\_PATIENT d) INVALID\_RECORD: code 03 stays invalid while 04 is added (AD-11, R-11) |
| BT-14  | a\) nothing listens on the port b) 200 with an HTML error page                       | lookup("P1")                          | a\) DIRECTORY\_UNAVAILABLE b) INVALID\_RECORD                                     |
| BT-15  | Flag file: a) value true b) value false c) value yes d) line missing e) file missing | isOn()                                | a\) true. All others false                                                        |

![Figure 4.2](images/figure-4-2.png)

*Figure 4.2. Sequence diagram of two registry faults, BT-11 and BT-12. Both end in the same safe refusal after one attempt.*

**Two contract tests in one.** AD-01 to AD-11 of Milestone 3 run against the scripted registry double. BT-11 to BT-14 ask the same questions of the real client. If both give the same answers, the coordinator can use either one.

## 4.4 Why a mock would defeat the purpose (§13.9)

A mock returns what we told it to return. If a boundary test replaces the file parser with a mock that returns AP-101, the test shows that our gate can use AP-101. It does not show that our adapter can read a tab, a date, a Windows line end or a broken line. Those are exactly the faults that happen at this boundary.

- **A mocked parser** would pass BT-05 to BT-09 even if the adapter skipped broken lines, because no broken line would exist.
- **A mocked HTTP client** would throw a timeout when told to. It would never show that a timeout which covers only the headers lets the body hang. BT-12 finds that, because a real server holds back a real body.
- **The mock repeats our own belief** about the other side. If the belief is wrong, the test and the code are wrong together, and both are green.

Doubles are still right one level higher. RG-01 to RG-14 use a fake register, because their question is about the rule. One limit stays: our local server is also only a stand-in. Whether the real registry behaves the same way is an assumption until somebody tests against it.

## 4.5 End-to-end journeys and the feature flag (§13.3, 13.6 and 13.7)

Each journey starts the whole program with its own flag file, register file, local registry server and fixed clock. It checks what the receptionist sees and what is stored.

<table>
<colgroup>
<col style="width: 10%" />
<col style="width: 26%" />
<col style="width: 36%" />
<col style="width: 27%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>ID</strong></th>
<th><strong>Setting</strong></th>
<th><strong>Steps</strong></th>
<th><strong>Expected result and state</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td>J-01</td>
<td><strong>Flag OFF</strong> (default). The register file is broken on purpose</td>
<td>1. Book P1 with D1, 09:00 to 09:30
2. Book P2 with D2, 10:00 to 11:00
3. Book P6 with D1, 10:00 to 10:30</td>
<td>1 and 2: CONFIRMED A1 and A2. 3: REJECTED_REFERRAL_DISABLED. The broken file causes no error, which proves that it was not read. 2 records, 2 messages</td>
</tr>
<tr class="even">
<td>J-02</td>
<td><strong>Flag ON</strong>, valid AP-101</td>
<td>1. Book P6 with D1, 09:00 to 09:30
2. List the appointments of P6</td>
<td>1: CONFIRMED A1, approval AP-101 shown. 2: A1 is in the list. 1 record, 1 message</td>
</tr>
<tr class="odd">
<td>J-03</td>
<td><strong>Flag ON</strong>, sample register</td>
<td>1. Book P7 (no record) with D1
2. Book P8 (expired) with D1
3. Book P6 with D1, 09:00 to 09:45
4. Book P6 with D1, 09:00 to 09:30
5. Book P6 with D1, 11:00 to 11:30</td>
<td>1 and 2: REJECTED_NO_VALID_APPROVAL. 3: REJECTED_DURATION. 4: CONFIRMED A1, so no refusal used an ID. 5: REJECTED_ACTIVE_LIMIT. At the end 1 record, 1 message</td>
</tr>
<tr class="even">
<td>J-04</td>
<td><strong>Flag ON</strong>, A1 of P1 with D2 is already booked, then line 4 of the register is broken</td>
<td>1. Book P6 with D1
2. Book P2 with D1, 09:00 to 09:30
3. List today’s appointments</td>
<td>1: REJECTED_APPROVAL_REGISTER_UNAVAILABLE, no crash. 2: CONFIRMED A2. 3: A1 is unchanged. 2 records, 2 messages</td>
</tr>
</tbody>
</table>

![Figure 4.3](images/figure-4-3.png)

*Figure 4.3. Interaction overview diagram of the four end-to-end journeys. Every path ends with a visible result and a checked store.*

![Figure 4.4](images/figure-4-4.png)

*Figure 4.4. Sequence diagram of journey J-04: the register has one broken line. The referral request fails closed, and the next Standard request still works.*

**Flag specification**

| **Flag item**         | **Specification**                                                                                                                                                                             |
|-----------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Name and default      | referral.booking.enabled, OFF. Only the exact text true means ON. A missing file, an empty value or a typing mistake means OFF                                                                |
| Where it is read      | FileReferralFlag reads config/clinic.properties at each referral request. Nothing else in the program reads it                                                                                |
| Why not at start-up   | A change at start-up would need a restart. Appointments are in memory (DN-01), so a restart would delete all of them. A rollback must not destroy data                                        |
| What the flag decides | Only whether the REFERRAL tier is open. The file paths, the registry address and the 2-second limit are configuration, not flags                                                              |
| Rollout               | 1\. Release with the flag OFF and run J-01. 2. Switch ON for one clinic day with a checked register file. 3. Look at every refused referral at the end of the day. 4. Keep it ON or roll back |

![Figure 4.5](images/figure-4-5.png)

*Figure 4.5. State machine of the feature flag referral.booking.enabled, from first release to removal. Anything that is not exactly “true” counts as Off.*

**Rollback plan.** Roll back if a referral patient is booked without a valid approval, if Standard bookings behave differently, or if the register is unreadable for more than one hour. Clinic IT changes one value. The next referral request is refused. No build, no new release and no restart is needed.

![Figure 4.6](images/figure-4-6.png)

*Figure 4.6. Activity diagram of the rollback, with one lane for each role. No new build and no restart are needed.*

**What a rollback does and does not undo**

| **After the rollback**         | **What happens**                                                                               |
|--------------------------------|------------------------------------------------------------------------------------------------|
| New referral requests          | Refused with REJECTED\_REFERRAL\_DISABLED                                                      |
| Standard and Priority/Chronic  | No difference                                                                                  |
| Existing referral appointments | Stay active and keep their slot. They can be cancelled, checked in and completed (R-23, RB-06) |
| Messages already sent          | Cannot be taken back. A person calls the patient if the clinic decides to cancel               |
| The register file              | Not read any more, and not changed                                                             |

**Flag retirement plan.** The flag is a release switch and must not stay for ever. It is removed when all three conditions are true: the clinic decided to keep referral booking, J-01 to J-04 were green for the released version, and there was no rollback for 30 days. Then one pull request makes these changes:

| **Deleted**                                              | **Changed**                                                                | **Kept**                                             |
|----------------------------------------------------------|----------------------------------------------------------------------------|------------------------------------------------------|
| ReferralFlag and FileReferralFlag                        | ReferralApprovalGate loses isOpenFor, and BookingCoordinator loses check 4 | ApprovalRegister, DoctorDirectory and their adapters |
| REJECTED\_REFERRAL\_DISABLED and its message             | HospitalBookingApp creates one object less                                 | ReferralPatientPolicy and all limits                 |
| Tests RG-02, RB-02, BT-15, and the referral step of J-01 | RG-01 no longer checks a flag. RB-06 is no longer needed                   | J-02 to J-04 become the normal journeys              |
| The line referral.booking.enabled in clinic.properties   | ADR-002 gets the status “flag retired on” with a date                      | Steps 1 and 2 of J-01 as a regression check          |

## 4.6 Five-stage CI/CD pipeline (§13.4)

![Figure 4.7](images/figure-4-7.png)

*Figure 4.7. The five-stage pipeline. Each arrow means “only if the stage before passed”. Cheap checks come first, so most mistakes are reported early.*

| **Stage**                     | **What runs**                                                                                                        | **Gate: it stops when**                                                             | **Time target** |
|-------------------------------|----------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------|-----------------|
| 1 Compile & architecture      | Java 17 compile, check-layers.sh with the matrix and the legacy rule, check.sh for the documents                     | It does not compile, an import breaks the matrix, or a required document is missing | Under 1 minute  |
| 2 Fast unit suite             | TC, AD, BK, DC, ST, LC, RP, RG, RB, CT-1 to CT-4 for three policies, CH-01 to CH-13                                  | One test fails, or the stage finds no test                                          | Under 1 minute  |
| 3 Boundary & contract suite   | BT-01 to BT-15 with temporary files and a local server                                                               | One test fails, a port stays open, or no test is found                              | Under 2 minutes |
| 4 End-to-end journeys         | J-01 with the flag OFF, then J-02 to J-04 with the flag ON, each in a new process                                    | One journey shows another text or another store                                     | Under 3 minutes |
| 5 Release artefact & evidence | Packs the program once and stores it with a version, a checksum, the test reports, ADR-002 and the default flag file | The default flag file does not say OFF, or the artefact cannot be built             | Under 1 minute  |

- **Order.** The stages go from cheap to expensive. Stage 3 does not start when a unit test fails.
- **Same artefact.** Stage 5 builds the artefact once. Clinic IT receives that file, not a new build.
- **Reading a failure.** Look at the first red stage and the name of the first failing test. If the tab check is removed from the parser, stages 1 and 2 stay green and BT-05 turns red in stage 3. That is the reason why stage 3 exists.

> **What exists today.** The repository has one workflow, ci.yml, with three steps: check.sh (required documents, headings, pictures and no empty fields), check-layers.sh (the dependency matrix of ADR-001) and test-check-layers.sh (LC-01 to LC-07 on small fixture files). Together they are the document and architecture part of stage 1. Stages 2 to 5 need code, so they are a design, and the time targets are our goals, not measurements. The legacy rule and its test LC-08 are added with the Milestone 4 files.

## 4.7 Integration, Delivery and Deployment (§13.5)

![Figure 4.8](images/figure-4-8.png)

*Figure 4.8. Where Continuous Integration, Continuous Delivery and Continuous Deployment end. Our target is Delivery. Only the last step differs from Deployment.*

| **Term**               | **Meaning**                                                                              | **In our project**                                                                                 |
|------------------------|------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|
| Continuous Integration | Everybody merges small changes often, and each merge is built and tested automatically   | Partly. The document check runs on every pull request. Most merges came in one batch (Section 3.2) |
| Continuous Delivery    | Each version that passes all stages could be released at any time. A person decides when | Our target. Stage 5 ends with a release candidate                                                  |
| Continuous Deployment  | Each version that passes all stages goes live without a human decision                   | Not wanted. A clinic needs a person who decides, and we have no production system                  |

The flag separates two decisions. **Delivering** the referral code is a technical step. **Releasing** it to the receptionist is a decision of the clinic, and it can be taken days later.

![Figure 4.9](images/figure-4-9.png)

*Figure 4.9. Deployment diagram. Still one process on one computer. The two small files are new; the registry is reached over HTTP.*

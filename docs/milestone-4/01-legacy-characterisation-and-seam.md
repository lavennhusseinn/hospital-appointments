# 2. Legacy Code Characterisation, Seam & Safe Refactoring Plan

*Specification mapping: Deliverable 4.1 · Textbook Chapter 11 (Sections 11.1 to 11.6)*

Legacy code is code without tests. Its age does not matter. The order of work is always the same: observe, make the smallest edit that allows a test, pin today’s behaviour, reshape in small steps, and only then change behaviour as a separate decision.

## 2.1 The report as found (§11.1)

> **No starter file was provided.** The module gave no source file for LegacyClinicBillingReport. The facts marked “given” come from the specification. The facts marked “constructed” are our values, and CH-01 to CH-13 pin this described version. If a starter file is given later, only the constructed values and the tests that use them change.

The report lists unpaid consultation invoices that are past their due date and adds a late-payment penalty.

| **What the report does**                                                                                                              | **How we know it** | **Status**  |
|---------------------------------------------------------------------------------------------------------------------------------------|--------------------|-------------|
| It reads the system date directly                                                                                                     | Specification      | Given       |
| It has fixed rates for two categories inside one long method, and builds the text table in the same method                            | Specification      | Given       |
| Any other category falls into the final else branch and pays a default rate                                                           | Specification      | Given       |
| STANDARD: 7 free days, then 2.00 a day, at most 40.00                                                                                 | Our description    | Constructed |
| PRIORITY: 14 free days, then 1.00 a day, at most 20.00                                                                                | Our description    | Constructed |
| Else branch: 5.00 a day from day 1, no maximum                                                                                        | Our description    | Constructed |
| Columns: patient (8 characters), category (12), days (5, right), penalty (10, right, 2 decimals). Two header lines and one total line | Our description    | Constructed |

![Figure 2.1](images/figure-2-1.png)

*Figure 2.1. Before: the legacy report as we describe it. One public method holds every rule, and three hidden dependencies (red) decide its output.*

![Figure 2.2](images/figure-2-2.png)

*Figure 2.2. Activity diagram of generate() as found. The red branch is the suspected defect SD-01: every text that is not exactly STANDARD or PRIORITY ends there.*

## 2.2 Smells and hidden dependencies (§11.1 to 11.2)

A smell is a reason to look closer, not a verdict. Each row therefore names a concrete difficulty of change. The numbers continue SM-1 to SM-6 from Milestone 2.

| **ID** | **Smell**                          | **Evidence**                                                                                                     | **Difficulty it causes**                                                          |
|--------|------------------------------------|------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------|
| SM-7   | Hidden dependency: clock           | LocalDate.now() inside generate()                                                                                | The text changes every day, so no test can compare it with a fixed answer         |
| SM-8   | Hidden dependency: global data     | Legacy​Billing​Data.loadRows() is called inside the method                                                         | A test cannot choose its own invoices                                             |
| SM-9   | Hidden dependency: locale          | String.format without a locale                                                                                   | The same data prints 2.00 on one computer and 2,00 on another                     |
| SM-10  | Long Method                        | Reading, rules, formatting and totals in one method                                                              | To change a rate, one must read the table layout as well                          |
| SM-11  | Magic numbers, duplicated branches | 7, 2.00, 40.00 and 14, 1.00, 20.00. Each free-day number appears twice, in the comparison and in the subtraction | A change in one of the two places gives a wrong penalty without an error          |
| SM-12  | Text as type, open else            | category is compared with "STANDARD" and "PRIORITY"                                                              | A new category or a typing mistake is charged at a rate that nobody chose (SD-01) |

**Not every smell needs work.** The report also joins text with + in a loop. That is slow only for very long reports, and nobody has asked for a change there, so we leave it alone until the final tidy step.

## 2.3 Seam design (§11.4)

A seam is a place where the behaviour can be changed without editing the code at that place. The report needs one seam that covers two hidden dependencies, the clock and the data.

| **Element**             | **Design**                                                                                                                                      |
|-------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|
| Public entry, unchanged | generate() : String is static and public. Name, parameters and result stay as they are, so every existing caller still works                    |
| The seam, new           | generate(rows, today) : String is static and package-private. It holds the old body, moved without any other edit                               |
| Connection              | The public method does one thing: it calls the new method with Legacy​Billing​Data.loadRows() and LocalDate.now()                                 |
| Enabling point          | The argument list. Production passes the live values. A test passes its own list and 2026-12-15                                                 |
| Why package-private     | Tests in the same package can reach it, and other packages cannot start to depend on it                                                         |
| Not part of the seam    | The locale (SM-9). The test sets the default locale to Locale.ROOT before each test and restores it afterwards. CH-11 pins the comma on purpose |

![Figure 2.3](images/figure-2-3.png)

*Figure 2.3. Sequence diagram of the seam. Both callers reach the same body. Only the enabling point differs: production passes the live values, the test passes fixed ones.*

**Why not an injected ClinicClock?** Milestone 2 uses that port for the booking coordinator. Here the method is static, there is no object to inject into, and a new interface would be a larger edit before any test exists. The smallest seam wins. It also keeps the legacy package free of any import from the domain.

## 2.4 Characterisation test table (§11.3)

These tests record what the report does today. Green means “unchanged”. It does not mean “correct”. All tests call generate(rows, 2026-12-15), and every invoice is unpaid unless the row says otherwise. “Days” means days after the due date.

| **ID**    | **Arrange**                                                               | **Assert: pinned today**                                      | **Class**                              |
|-----------|---------------------------------------------------------------------------|---------------------------------------------------------------|----------------------------------------|
| CH-01     | Empty list                                                                | Two header lines, then TOTAL with 0 unpaid and 0.00           | Expected                               |
| CH-02     | STANDARD, 7 days                                                          | Listed with 0.00 and counted as 1 unpaid                      | Surprising: free days are listed (Q-1) |
| CH-03     | STANDARD, 8 days                                                          | Penalty 2.00. First day after the free days                   | Expected                               |
| CH-04     | STANDARD, a) 26 b) 27 c) 28 days                                          | a\) 38.00 b) 40.00 c) 40.00. The maximum is reached on day 27 | Expected                               |
| CH-05     | PRIORITY, a) 14 b) 15 days                                                | a\) 0.00 b) 1.00                                              | Expected                               |
| CH-06     | PRIORITY, a) 33 b) 34 c) 35 days                                          | a\) 19.00 b) 20.00 c) 20.00                                   | Expected                               |
| CH-07     | a\) Due today, 0 days b) STANDARD, 30 days, paid                          | Neither is listed or counted                                  | Expected                               |
| **CH-08** | **REFERRAL, a) 1 b) 10 c) 100 days**                                      | **a) 5.00 b) 50.00 c) 500.00. No free day, no maximum**       | **Suspected defect SD-01**             |
| CH-09     | a\) standard (small letters), 8 days b) PRIORITY\_​CHRONIC, 10 days        | a\) 40.00 instead of 2.00 b) 50.00 instead of 0.00            | Suspected defect, same cause           |
| CH-10     | P1 STANDARD 8, P2 PRIORITY 15, P6 REFERRAL 10 days                        | The full text of Figure 2.4, character by character           | Expected, except the P6 line           |
| CH-11     | As CH-03, default locale Germany                                          | 2,00 with a comma                                             | Surprising (Q-2)                       |
| CH-12     | Category is missing (null), a) 3 days b) paid                             | a\) Null​Pointer​Exception b) no error, the row is skipped      | Unknown (Q-3)                          |
| CH-13     | Public generate() and the original copy of the class, same rows, same day | The two texts are equal                                       | Check of the seam itself               |

![Figure 2.4](images/figure-2-4.png)

*Figure 2.4. The report text of test CH-10 exactly as it must stay, with our notes beside it. The P6 line shows what SD-01 does to a referral patient.*

![Figure 2.5](images/figure-2-5.png)

*Figure 2.5. Penalty by days overdue for the three branches. The third line has no free days and no maximum, which is why we suspect a defect.*

## 2.5 Suspected Defect log (§11.3)

| **Field**                          | **SD-01**                                                                                                                                         |
|------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------|
| Title                              | A category that is not STANDARD or PRIORITY is charged 5.00 a day, with no free days and no maximum                                               |
| Where                              | The final else branch of Legacy​Clinic​Billing​Report.generate()                                                                                     |
| Evidence                           | CH-08 and CH-09. A referral patient 10 days late pays 50.00. A Standard patient pays 6.00 for the same delay, and a Priority patient pays nothing |
| Why we suspect a defect            | No rule R-1 to R-23 mentions this rate. The branch also catches typing mistakes and the name PRIORITY\_​CHRONIC, which our own system uses         |
| Why it matters now                 | CR-01 creates real REFERRAL patients. From the first unpaid referral invoice, the report would bill an amount that nobody approved                |
| What we do in this milestone       | Nothing to the behaviour. CH-08 and CH-09 pin it, and the refactored design gives the branch a visible name (ANY\_​OTHER\_​TEXT\_​RULE)              |
| Question for the requirement owner | Which penalty applies to referral patients, and should an unknown category stop the report or be listed as “unknown category”?                    |
| Owner and status                   | Clinic manager (requirement owner) · Open. Logged for the owner’s decision and not changed in this milestone                |
| How it will be closed              | Step RF-7, in its own pull request. CH-08 and CH-09 are then replaced on purpose by tests of the new rule                                         |

**Open questions that are not called defects.** Q-1: should invoices inside the free days be listed at all (CH-02)? Q-2: should the decimal sign be fixed (CH-11)? Q-3: what should happen to a row without a category (CH-12)?

## 2.6 Step-by-step refactoring sequence (§11.5 to 11.6)

Each row is one commit. CH-01 to CH-13 run after every step and do not change between RF-2 and RF-6. If one test fails, the step is undone and repeated in a smaller form.

| **Step** | **Refactoring**                            | **What moves**                                                                                 | **Guard**                                                      |
|----------|--------------------------------------------|------------------------------------------------------------------------------------------------|----------------------------------------------------------------|
| RF-0     | Add the seam (Change Function Declaration) | The body moves to generate(rows, today). The old method calls it                               | Compiler, reading, and CH-13 as a first probe                  |
| RF-1     | Pin                                        | CH-01 to CH-13 are added. No production code changes                                           | Each expected text is read by a person, not only copied        |
| RF-2     | Extract Method                             | The three branches become penaltyFor(category, daysLate)                                       | CH-02 to CH-09                                                 |
| RF-3     | Extract Method                             | Line, header and total become formatLine, formatHeader and formatTotal                         | CH-01, CH-10, CH-11                                            |
| RF-4     | Extract Class, Move Method                 | Free days, rate and maximum become the value object PenaltyRule. The calculation moves into it | CH-02 to CH-09, most of all the edges 7/8, 14/15, 26/27, 33/34 |
| RF-5     | Extract Class, Move Method                 | The three format methods move to Billing​Report​Formatter                                        | CH-01, CH-10, CH-11                                            |
| RF-6     | Rename, tidy                               | Clear names, for-each loop, StringBuilder                                                      | All 13                                                         |
| RF-7     | **Functional change, not a refactoring**   | Only after the answer to SD-01. Own branch, own tests, own review                              | CH-08 and CH-09 replaced, all others unchanged                 |

![Figure 2.6](images/figure-2-6.png)

*Figure 2.6. Activity diagram of the small-step sequence. The same suite runs after every step. A red result means undo the step, not repair forward.*

**Why RF-4 keeps the behaviour.** The old Standard branch says: if more than 7 days, take (days − 7) × 2.00, and cut at 40.00. PenaltyRule says: if days are at most 7, return 0; otherwise return the smaller of (days − 7) × 2.00 and 40.00. The first condition is the same one turned around. The Priority branch is equal with 14, 1.00 and 20.00. For the else branch, 0 free days and no maximum give 5.00 × days.

![Figure 2.7](images/figure-2-7.png)

*Figure 2.7. After RF-6: the same public signature, three small owners. The odd third rule now has a name, so nobody can overlook it.*

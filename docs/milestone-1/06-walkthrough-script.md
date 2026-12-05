# 06 — In-Class Walkthrough Script (≈ 8–10 minutes)

> Supports rubric criterion 5. This is a speaking plan, not an assessed deliverable. Both members speak.

| Time | Speaker | Show | Key points to say |
|---|---|---|---|
| 0:00–1:30 | Zhin | Doc 01 §1–2 | Actor = outpatient receptionist. Improvement = an explainable decision and no overlapping doctor appointments. Boundary = one in-memory coordinator with sample data. Name 2–3 deferred items (billing, wards, login) to show the scope is deliberate |
| 1:30–2:30 | Zhin | Doc 01 §4 | DN-01 in-memory (limitation: a restart loses data; trigger: a story needs persistence). DN-02 invalid period as a result value (trigger: UI needs field-level errors) |
| 2:30–4:30 | Zhin | Doc 02 §1.1 → §3 | Before: live list getter (S1), public fields (S2), no interval invariant (S3). After: `TimeSlot` value object, immutable `Appointment`, `List.copyOf`, `TierPolicy`, `BookingOutcome`. Read one multiplicity aloud from both ends |
| 4:30–5:30 | Zhin | Doc 02 §4.2 | Trace the conflicting request: who keeps INV-5, and why `nextNumber` and the list do not change |
| 5:30–7:00 | Laven | Doc 03 §2, §3, §4 | Backlog order and why US-02 comes next. The INVEST concern we fixed ("free slots for the day" → one slot). Walk AQ-03 (adjacency) and AQ-05 (invalid period), stressing "state afterwards" |
| 7:00–8:00 | Laven | Doc 04 View C, then the GitHub Actions tab | View C says "no appointment was created". Show a green CI run and the PR review record |
| 8:00–9:00 | Laven | Doc 04 §2 | 18 h available − 3 h reserve = 15 h budget. 12 h selected, 3 h buffer. The optional Java implementation is deliberately not selected. Replan rule: trim wireframe polish for Views A and B before cutting AAA specifications or review |
| 9:00–10:00 | Zhin & Laven | — | Questions. Both members should be able to answer "which class keeps invariant X true?" |

**Likely questions to rehearse**
- *Why `[start, end)`?* So that 09:00–09:30 and 09:30–10:00 can both be booked. AQ-03 tests it.
- *Why not `PriorityAppointment extends Appointment`?* Tier decides **whether** an appointment may be created. It does not make a different kind of appointment (composition over inheritance, §2.5).
- *Does "available" guarantee the booking?* No. It is a read-only snapshot, and tier limits are not checked (A-6).
- *Why are there 3 hours unallocated?* That is the uncertainty buffer, not spare capacity for US-03.
- *Where is the code?* The specification makes Java optional. We chose design, planning and a simulated sprint. Acceptance is shown by AAA desk-checks against the UML model.

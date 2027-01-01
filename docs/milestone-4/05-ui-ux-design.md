# 7. UI/UX Design for CR-01

This section continues the screens of Milestone 1 (Section 5.3), Milestone 2 (Section 6) and Milestone 3 (Section 7). The screens are design proposals, not pictures of a running program. They are built from Word shapes, so text, colours and boxes can be edited.

## 7.1 Screen flow

![Figure 7.1](images/figure-7-1.png)

*Figure 7.1. Screen flow for Sprint 3. Yellow screens are new. Each refusal offers one next step, and none of them is “try again until it works”.*

## 7.2 Screens

![Figure 7.2](images/figure-7-2.png)

*Figure 7.2. Booking form (View A) for a referral patient. The form itself does not change. Only the check list on the right is longer.*

![Figure 7.3](images/figure-7-3.png)

*Figure 7.3. Confirmed referral booking (journey J-02). The approval ID is shown, so the receptionist can answer a question from the Referral Office.*

![Figure 7.4](images/figure-7-4.png)

*Figure 7.4. The new refusals (View B). Each card says that nothing was booked, gives the reason in plain words and offers one next step.*

![Figure 7.5](images/figure-7-5.png)

*Figure 7.5. Today's list after a rollback. Referral booking is off again, but A1 keeps its state and its buttons (R-23).*

![Figure 7.6](images/figure-7-6.png)

*Figure 7.6. The same steps on a phone or small tablet, still used by the receptionist.*

## 7.3 One message for every new outcome

| **Result**                                  | **What the receptionist reads**                                                       | **Next step offered**    |
|---------------------------------------------|---------------------------------------------------------------------------------------|--------------------------|
| CONFIRMED, referral patient                 | Confirmed, with ID, patient, doctor, time and approval ID                             | New booking              |
| REJECTED\_REFERRAL\_DISABLED                | Referral booking is switched off. The clinic does not book referral patients here yet | Use the paper route      |
| REJECTED\_NO\_VALID\_APPROVAL               | No approval covers this patient for this doctor and this date                         | Call the Referral Office |
| REJECTED\_APPROVAL\_REGISTER\_UNAVAILABLE   | The approval list cannot be read. This does not mean that the approval was refused    | Tell Clinic IT           |
| REJECTED\_ACTIVE\_LIMIT, REJECTED\_DURATION | Same messages as for the other tiers, without numbers                                 | Change the request       |

## 7.4 Design choices and the rules behind them

| **Choice**                                      | **Rule or reason**                                                                                                                                                               |
|-------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| The booking form has no new field               | The tier comes from the registry (R-11) and the approval from the register (R-19). Typing neither of them removes two sources of mistakes                                        |
| No limits such as “0 of 1” on the screen        | BookingPolicy returns a decision, not its limits (Milestone 2, Section 6.5). Milestone 3, Figure 7.2 showed them, but the contract never delivered them. We keep to the contract |
| “No approval” is red, “cannot be read” is amber | Red is a clear no. Amber means that we do not know. This follows the colour rule of Milestone 2, Section 6.4                                                                     |
| Every refusal says that nothing was booked      | As in Milestone 3 (R-12): the receptionist must not tell a patient that a booking exists                                                                                         |
| No “try again” button for a broken file         | Trying again does not repair a file. A person must act                                                                                                                           |
| The approval ID is shown only after success     | The gate returns it with the decision, and it reaches the screen as the reason text of BookingOutcome                                                                            |
| Words support every colour                      | Each card starts with a sentence that is clear without seeing red, amber or green                                                                                                |
| Buttons in the list do not depend on the flag   | R-23: existing referral appointments stay usable after a rollback                                                                                                                |

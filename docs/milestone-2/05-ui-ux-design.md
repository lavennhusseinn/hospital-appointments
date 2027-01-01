# 6. UI/UX Design for the Sprint 1 Stories

This section updates the screens of Milestone 1 (Section 5.3 there) for the two new rules. It is a proposal for a finished application, not a picture of a running program. The planned delivery route is still a thin console view. This time every screen is built from Word shapes, so text, colours and boxes can be edited.

## 6.1 Screen flow

![Figure 6.1](images/figure-6-1.png)

*Figure 6.1. Screen flow. Yellow parts are new since Milestone 1. Every path ends with a clear next step.*

![Figure 6.2](images/figure-6-2.png)

*Figure 6.2. Interaction overview diagram of one phone call. Each “ref” frame points to a sequence diagram.*

## 6.2 Screens

![Figure 6.3](images/figure-6-3.png)

*Figure 6.3. Availability check, the “not available” answer (TC-02). The screen explains the overlap and offers one next step.*

![Figure 6.4](images/figure-6-4.png)

*Figure 6.4. Booking form (View A, US-01). The clinic time is always visible, because a start before it is refused (R-9).*

![Figure 6.5](images/figure-6-5.png)

*Figure 6.5. Outcome screen for CONFIRMED_NOTIFICATION_FAILED (TC-17). It says first that the booking is safe, then what to do.*

![Figure 6.6](images/figure-6-6.png)

*Figure 6.6. Outcome messages (View B). One message for each other OutcomeType. The past-date message is new.*

![Figure 6.7](images/figure-6-7.png)

*Figure 6.7. The same steps on a phone or small tablet, still used by the receptionist.*

## 6.3 One message for every outcome

| **Result**                      | **What the receptionist reads**                                        | **Next step offered**                  |
|---------------------------------|------------------------------------------------------------------------|----------------------------------------|
| CONFIRMED                       | Confirmed, with ID, patient, doctor and time. The patient was notified | New booking                            |
| CONFIRMED\_NOTIFICATION\_FAILED | Booked. The confirmation could not be sent                             | Tell the patient directly              |
| INVALID\_PERIOD                 | The end time must be after the start time, on the same day             | Correct the End field                  |
| REJECTED\_PAST\_DATE            | This start has passed, with the clinic time                            | Correct the Start field                |
| REJECTED\_ACTIVE\_LIMIT         | The patient has the highest number of active appointments for the tier | Choose another patient                 |
| REJECTED\_DURATION              | The length is outside the range for the tier                           | Change the time                        |
| REJECTED\_DOCTOR\_UNAVAILABLE   | The doctor has another appointment during this time                    | Change the time, or check availability |
| AVAILABLE                       | The doctor is free. Nothing was booked or held                         | Book this slot                         |
| UNAVAILABLE                     | The doctor has another appointment during this time                    | Try another time                       |

## 6.4 Design choices and the rules behind them

| **Choice**                                  | **Reason**                                                                                            |
|---------------------------------------------|-------------------------------------------------------------------------------------------------------|
| The clinic time is always on the screen     | R-9 depends on it. Without it, “this start has passed” would be hard to understand                    |
| “Booked” comes before “could not be sent”   | The appointment is stored. If the failure came first, the receptionist might book again (TC-18)       |
| The failed message is amber, not red        | Red means “no” on every other screen                                                                  |
| There is no “send again” button             | The design makes one attempt only (Section 3.4). A button would promise something that does not exist |
| A past start is shown at the field          | The receptionist sees which entry to correct, and the other entries stay                              |
| The four checks are listed next to the form | They are in the same order as in BookingCoordinator, so the first failing one is the one shown        |
| Symbols and words support every colour      | The result is clear without seeing red and green                                                      |
| Text contrast is at least 4.5 to 1          | The text and background pairs of the screens were calculated. The lowest value is 5.4 to 1            |

## 6.5 One consequence of the new design

The Milestone 1 screens showed numbers such as “2 of 2 active” and “15 to 30 minutes”. The limits are now inside the policy classes, and evaluate returns only a decision. The new messages therefore name the reason without the numbers. This is a real loss for the receptionist. If the team wants the numbers back, BookingPolicy or BookingOutcome must carry them, and that is a change of the contract. We record it as an open question for Sprint 2 and do not hide it in the view.

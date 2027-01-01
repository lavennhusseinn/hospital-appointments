# 7. UI/UX Design for the Sprint 2 Stories

This section adds the screens for US-03, US-04 and US-05 to the designs of Milestone 1 (Section 5.3) and Milestone 2 (Section 6). As before, these are design proposals, not screenshots of a running program. The scope has not changed: Sprint 2 delivers the design and a thin console view.

## 7.1 Screen flow

![Figure 7.1](images/figure-7-1.png)

*Figure 7.1. Screen flow for Sprint 2. Yellow screens are new. Red screens are the three registry outcomes.*

## 7.2 Screens

![Figure 7.2](images/figure-7-2.png)

*Figure 7.2. Booking form (View A). The receptionist types only the patient ID; the tier and the active count come from the registry (R-11). The check list now has five steps.*

![Figure 7.3](images/figure-7-3.png)

*Figure 7.3. The three registry outcomes (View B). Each says that nothing was booked and gives one next step.*

![Figure 7.4](images/figure-7-4.png)

*Figure 7.4. A patient's active appointments (US-03). Buttons appear only for operations the current state allows at this time.*

![Figure 7.5](images/figure-7-5.png)

*Figure 7.5. Cancelling (US-04). The dialog says what will change before anything changes.*

![Figure 7.6](images/figure-7-6.png)

*Figure 7.6. The same cancel one minute too late (ST-02). The state is unchanged and the screen offers the operations that are still allowed.*

![Figure 7.7](images/figure-7-7.png)

*Figure 7.7. Today's list at 09:35. Final appointments show no buttons; the others show only their allowed operations (Section 3.3).*

![Figure 7.8](images/figure-7-8.png)

*Figure 7.8. The same steps on a phone or small tablet, still used by the receptionist.*

## 7.3 Design choices and the rules behind them

| **Choice**                                                                     | **Rule or reason**                                                                                             |
|--------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------|
| The tier is shown, never typed                                                 | R-11; removes the Milestone 2 limitation that the caller supplied the tier                                     |
| A registry failure always says "nothing was booked"                            | R-12, DN-03: the receptionist must not tell a patient that a booking exists                                    |
| Buttons follow the state table                                                 | R-14 to R-17: an impossible operation is not offered, and if it is attempted anyway the rejection explains why |
| The cancel dialog lists the effects                                            | R-13: the slot and the active count are freed, and the cancel cannot be undone (R-17)                          |
| Cancelled, completed and no-show appointments are hidden from the patient list | R-13: they do not count; the full history is in today's list                                                   |

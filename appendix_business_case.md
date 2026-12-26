# Appendix: Indicative business case

[Back to README](README.md) · Test and rollout: [04_test_and_rollout.md](04_test_and_rollout.md) · Supporting material: [Excel model](model/loan_process_business_case.xlsx)

**This is a first estimate. It is not the main result of the project.** A finance team must confirm it.

Volumes and rates come from the 2016 log. All costs, effects, margins and money results on this page are my own estimates.

**Stage 1** is the checklist and the contact plan. Its status is "Test first". **Stage 2** is the automatic document check. Its status is "Not recommended yet".

## Result (all values are estimates)

| | Low | Base | High |
| --- | --- | --- | --- |
| **Stage 1:** five-year NPV | -€373,000 | **€174,000** | €1,048,000 |
| **Stage 1:** result if the test shows no effect | -€162,000 | -€128,000 | -€121,000 |
| **Stage 2:** five-year NPV | -€449,000 | -€277,000 | €153,000 |

All values are before tax, at a discount rate of 8%. The row for a test with no effect is not discounted. The five-year NPV counts only the cash that arrives in years 1 to 5. Stage 2 comes on top of stage 1. The low case assumes that nobody stops the plan.

**Longer view.** The loans made in years 1 to 5 keep paying interest after year 5. Counted to their last payment, the stage 1 NPV is €621,000 in the base case, -€299,000 in the low case and €2,289,000 in the high case (estimates). The five-year NPV stays the main figure.

## From returned documents to loans (estimates, per full year)

A returned document is not a loan. The bank can still refuse the customer, or the application can be cancelled later.

| | Low | Base | High |
| --- | --- | --- | --- |
| Customers waiting on day 10 (measured) | 15,520 | 15,520 | 15,520 |
| Gain in returned documents | 1 point | 3 points | 5 points |
| **Extra customers who return documents** | **155** | **466** | **776** |
| **Extra customers who get a loan** | **72** | **288** | **600** |
| Extra customers who return documents but get no loan | 83 | 178 | 176 |

- **Share that gets a loan.** In 2016, 77.3% of the files returned after day 10 went ahead. The base case cuts this by 20% (estimate), because these customers needed more contact.
- **The opportunity is cancelled applications only.** Of the 15,520 customers, 8,285 were later cancelled with no documents. 7,209 returned documents without the new plan, and the bank refused 26.
- **The test includes all 15,520 customers.** On day 10, nobody knows which of them will be cancelled later.

## Cash flow by year (estimates, base case, EUR)

**Timing**

- Year 0 is the day of the decision to start. Month 1 is the first month after it. There is no calendar date, because this is an independent project.
- Months 1 and 2: preparation. No customer is in the new process.
- From month 3: the test. Half of the waiting customers are in the new process for 6.7 months.
- Month 12: rollout to all customers. Year 1 therefore holds 36% of a full year. Years 2 to 5 hold 100%.
- Stage 2 is decided in month 11 and built in months 12 to 18. Year 2 holds half a year of use.
- New loans stop after year 5. The loans already made keep paying interest until year 20.

**Stage 1**

| | Year 0 | Year 1 | Year 2 | Year 3 | Year 4 | Year 5 | Years 6 to 20 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Extra customers who get a loan | 0 | 105 | 288 | 288 | 288 | 288 | 0 |
| Interest kept by the bank | 0 | 13,000 | 60,000 | 122,600 | 174,700 | 216,900 | 828,600 |
| Net staff time | 0 | -7,800 | -21,500 | -21,500 | -21,500 | -21,500 | 0 |
| Running cost | 0 | -25,000 | -25,000 | -25,000 | -25,000 | -25,000 | 0 |
| One-off cost | -90,000 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Net cash flow** | **-90,000** | **-19,800** | **13,500** | **76,100** | **128,200** | **170,400** | **828,600** |
| Running total | -90,000 | -109,800 | -96,200 | -20,100 | 108,100 | 278,500 | 1,107,100 |
| Present value at 8% | -90,000 | -18,300 | 11,600 | 60,400 | 94,300 | 116,000 | 446,700 |

The five-year NPV is €174,000: the present values of years 0 to 5 added together. The running total turns positive after 3.2 years. Longer view: the interest of years 6 to 20 adds €447,000, which gives €621,000.

**Stage 2**

| | Year 0 | Year 1 | Year 2 | Year 3 | Year 4 | Year 5 | Years 6 to 20 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Extra customers who get a loan | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Staff time saved | 0 | 0 | 23,900 | 47,700 | 47,700 | 47,700 | 0 |
| Running cost | 0 | 0 | -32,500 | -65,000 | -65,000 | -65,000 | 0 |
| One-off cost | 0 | 0 | -270,000 | 0 | 0 | 0 | 0 |
| **Net cash flow** | **0** | **0** | **-278,600** | **-17,300** | **-17,300** | **-17,300** | **0** |
| Present value at 8% | 0 | 0 | -238,900 | -13,700 | -12,700 | -11,800 | 0 |

The five-year NPV is -€277,000. The longer view gives the same result, because the base case has no extra loans from stage 2. The CashFlow sheet shows every year for all three scenarios.

## When loan interest is counted

Interest is counted in the year the customer pays it, not in the year the loan is made.

- An average loan has 86 monthly payments (7.2 years) and €3,756 of interest.
- Customers pay more interest at the start, because the open amount is larger: 22% in the first year of the loan and 79% in the first five years.
- Loans are made evenly during a year. A loan therefore brings half of its first-year interest (€415) in the calendar year in which it is made.
- The base case assumes that the bank keeps 30% of the interest after its own costs (estimate).

The log has no interest rate. [SQL 08](sql/08_offers.sql) finds the rate for each of the 17,228 loans from the amount, the monthly payment and the number of payments, and then splits every payment into interest and repayment.

**Limit.** The schedule assumes that the full loan is paid out on day one and that nobody repays early. In the log, the first withdrawal is 51% of the loan on average. Real interest may therefore be lower.

## Break-even (estimates, base case)

| | Stage 1 | Stage 2 |
| --- | --- | --- |
| **Gain needed in returned documents** | 1.8 points | 2.9 points |
| Extra customers a year who must return documents | 280 | 446 |
| Extra customers a year who must get a loan | 173 | 276 |
| **Gain assumed in the base case** | 3 points | 0 points |

These points give a five-year NPV of zero. For stage 1, the share who return documents after day 10 must rise from 46.4% to 48.2%. In the longer view, stage 1 needs 0.9 points and stage 2 needs 1.2 points.

**The decision rule and the break-even.** The [decision rule](04_test_and_rollout.md) needs a measured gain of 2.1 points or more. This shows that the gain is above zero. It does not prove that the gain is above the 1.8-point break-even. To show that, the test must measure about 3.9 points or more. After a rollout, the bank reviews the plan if the share of customers who return documents stays below 48.2%, which is today's 46.4% plus the break-even gain.

A weak plan with a true gain of 1 point passes the rule in 15% of cases. It would lose about €117,000 over five years (estimate).

## What the estimate shows

- **The value is in extra loans, not in staff time.** In the base case, stage 1 uses €21,000 more staff time a year than it saves (estimate), because of the new call on day 14.
- **The gain of 3 points is the least certain input.** In 126 published trials of letters, emails and other small changes, the average gain was [1.4 points](https://www.nber.org/papers/w27594) (DellaVigna and Linos, 2022). With 1.4 points, stage 1 would lose about €59,000 over five years (estimate). My base case is higher because the plan also has a call and 14 extra days. Test 2 must confirm it before the rollout.
- **One cost is not in the model.** Staff must also check the extra files that come back. That is about 270 hours, or €12,900 a year (estimate). Part of it may already be in the 30% of interest that the bank keeps after its own costs. Counted in full, the five-year NPV falls from €174,000 to about €130,000, and the break-even rises from 1.8 to about 2.0 points (estimates).
- **288 extra loans (estimate)** is a 1.7% increase. At the average loan of €18,909, that is about €5.4 million of new lending a year (estimate).
- **The money comes slowly.** Only 41% of the interest that the bank keeps arrives in the first five years.
- **The loss is limited.** If the test shows no effect, the bank stops and has spent about €128,000 (estimate): €115,000 of budget and €13,000 of staff time for the new calls.
- **Stage 2 needs extra customers.** Staff time does not pay for it.

![Sensitivity](images/sensitivity.png)

## Main inputs

| Input | Value | Type | Source |
| --- | --- | --- | --- |
| Customers with no documents 10 days after the offer | 15,520 a year | Measured | [SQL 05](sql/05_contact_after_the_offer.sql) |
| Share of them who return documents later | 46.4% | Measured | [SQL 05](sql/05_contact_after_the_offer.sql) |
| Share of these returned files that go ahead | 77.3% | Measured | [SQL 05](sql/05_contact_after_the_offer.sql) |
| Average interest over the full life of a loan | €3,756 | Calculated from the log | Accepted offers, [SQL 08](sql/08_offers.sql) |
| Extra staff time per request for missing documents | 14.4 minutes | Calculated from the log, cause not tested | Average of 43.9 minutes with one request and 29.5 with none. The medians are 32.0 and 21.2. The model uses averages, because an average times the number of files gives the total cost |
| Labour cost per hour, 2025 | €47.90 | Published | [Eurostat, 31 March 2026](https://ec.europa.eu/eurostat/product?code=ddn-20260331-2). This is the average for the whole Dutch economy, not a bank rate |
| Gain in returned documents (stage 1) | 1, 3 or 5 points | Estimate | Test 2 measures it. Published average for small changes: 1.4 points |
| Share of interest the bank keeps | 20%, 30% or 40% | Estimate | To confirm with Finance |
| One-off and running costs | See the Inputs sheet | Estimate | No quotes yet |

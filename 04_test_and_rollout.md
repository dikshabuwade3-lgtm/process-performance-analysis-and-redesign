# 4. Test and rollout

[Back to README](README.md) · Test size: TestSizing sheet in the [Excel model](model/loan_process_business_case.xlsx)

## What to do first

| Change | Status | Reason |
| --- | --- | --- |
| Personal checklist with the offer | **Test first** | 69% of returned files are incomplete. The log cannot show whether a checklist helps |
| Contact plan until day 27 | **Test first** | Follow-up records almost stop after week 1. The log cannot show whether more contact helps |
| A reason recorded on every call | **Recommended** | The log does not show why customers stop |
| One complete request per file | **Recommended** | 26% of returned files are flagged incomplete two or more times. The log does not show if staff asked in parts or if the customer sent the wrong document. Check a sample of these files first |
| The arrival date stored for each document | **Recommended** | The log cannot show the exact waiting time at the bank without it |
| Automatic document check | **Not recommended yet** | The data does not show that uploading is the problem. A 20% cut in requests saves about 1,100 of 20,400 staff hours a year, or 5% (estimate). Test the checklist first |

## Why a test comes first

The log does not show that more contact leads to more loans. For offers sent from 21 November 2016, the follow-up records in week 1 almost stop. The share of customers who returned documents stayed almost the same: 69.5%, against 69.8% before.

This is a link, not a cause. The two periods may differ for other reasons. A test with random groups removes this problem, because chance decides who gets the new contact plan and both groups run at the same time. [Finding 7](02_findings.md) has the details.

## The two tests

| | Test 1: checklist | Test 2: contact plan |
| --- | --- | --- |
| **Who is in the test** | New offers | Customers with no documents on day 10 |
| **Random split** | When the offer is sent, half and half | On day 10, half and half |
| **New group gets** | Checklist with the offer and a message on day 2 | Messages on day 10, 21 and 27, and a call on day 14 |
| **Other group gets** | Today's process | Today's process |
| **Main measure** | Customers who return a complete file the first time, as a share of all customers in the test | Documents returned |
| **When the result is counted** | Day 35 after the first offer, for both groups | Day 44 after the first offer, for both groups |
| **Rate today** | 21.7% | 46.4% |
| **Gain the test must be able to find** | 3.5 points | 3 points |
| **Customers needed** | 2,296 customers per group | 4,349 customers per group |
| **Time to recruit (estimate, at 2016 volumes)** | 1.8 months | 6.7 months |
| **Also watched** | Share of customers who return documents, files never flagged incomplete, refusals | Loans that go ahead, refusals, complaints |

Both tests use 95% confidence and 80% power. The measure, the group size and the decision rule are fixed before the start. The result is read once, in month 11 for test 2. The call on day 4 is today's call, and all customers still get it. The bank confirms in month 1 that staff still make it, because the records almost stop in November 2016.

**Why test 1 counts all customers.** Chance decides who gets the checklist, but not who returns a file. A checklist can also change who returns a file. If the test counts only returned files, the two groups may no longer be comparable. A gain of 3.5 points for all customers is about the same as 5 points for returned files.

The day 2 message is in test 1, because it reminds customers of the checklist. Test 2 measures the messages, the call and the 14 extra days together. It cannot show the effect of each part.

**Two separate random splits.** The checklist split and the contact split are made separately, at different times. The contact split is made inside each checklist group. Both contact groups then hold the same share of customers with a checklist.

**Customers who are in both tests.** They count in both tests, and each test compares only its own two groups.

- The contact split is made inside each checklist group, so the contact comparison stays fair.
- The checklist groups hold the same share of customers with the new contact plan, so the checklist comparison stays fair too.
- If the bank rolls out the checklist in month 5, both contact groups get it on the same date.
- The bank also looks at the contact result with and without the checklist. If the two results are clearly different, it reports both. This check can show only large differences.

## Decision rule for test 1

| Result | Decision |
| --- | --- |
| A gain of 2.4 points or more in complete files, and the share of customers who return documents is not clearly lower | Roll out to all customers |
| Any other result | Change the checklist and test again |

With 2,296 customers per group, a gain of 2.4 points or more is clearly above zero (95% confidence). The second condition matters because a long checklist may stop some customers. The bank reports refused files separately, because a refused file can also count as complete.

## Decision rule for test 2

| Measured gain in returned documents | Decision |
| --- | --- |
| 2.1 points or more, and loans are not lower than in the other group | Roll out to all customers |
| 2.1 points or more, but loans are lower or complaints are clearly higher | Do not roll out. Find the reason first |
| Below 2.1 points | Stop. The gain is not clearly above zero |

**What the rule shows, and what it does not.** With 4,349 customers per group, a measured gain of 2.1 points or more shows that the gain is above zero (95% confidence). It does **not** show how large the gain is. A measured gain of 2.1 points has a 95% range of 0.0 to 4.2 points. For this reason, the bank checks the share of customers who return documents every month after the rollout.

**How often a plan passes the rule for returned documents.** Any test result moves up or down by chance.

| True gain | 0 points | 1 point | 2 points | 3 points | 4 points | 5 points |
| --- | --- | --- | --- | --- | --- | --- |
| Chance to pass | 2.5% | 15% | 46% | 80% | 96% | 99.7% |

A plan with a true gain of 3 points passes in 80% of cases. A plan with no effect passes in 2.5% of cases.

**What published tests show.** Two large public teams in the United States ran 126 controlled trials of letters, emails and other small changes. The average gain was [1.4 points](https://www.nber.org/papers/w27594) (DellaVigna and Linos, 2022). None of my sources tests loan documents. My plan also has a call and 14 extra days, so I size the test for 3 points (estimate). If the true gain is 1.4 points, the plan passes in only 26% of cases. That is acceptable, because a gain below 1.8 points does not pay back in five years ([appendix](appendix_business_case.md)).

**What the test cannot show by month 11.** It is sized for returned documents. A clear result on loans needs about 10,600 customers per group and 16 months of recruiting (estimate).

## Rollout plan (estimated timing)

| Months | Work | Decision at the end |
| --- | --- | --- |
| 1 to 2 | Write checklists, set up messages, train staff, legal check | Start both tests |
| 3 to 5 | Test 1: checklist | End of month 5: roll out only if the measured gain is 2.4 points or more and returned documents are not clearly lower |
| 3 to 10 | Test 2: contact plan | Month 11: roll out only if the measured gain is 2.1 points or more and loans are not lower |
| 11 | Read the call reasons | Look at the automatic document check again only if the reasons show that sending documents is difficult |
| 12 to 18 | Automatic document check, only if it is recommended in month 11: build, 8 weeks of double checks, launch | Launch only if the check misses a missing document in fewer than 2% of files |

## KPIs

The monthly KPIs come from [11_monthly_kpis.sql](sql/11_monthly_kpis.sql).

| KPI | Today (measured) | Goal after stage 1 (estimate) | How often |
| --- | --- | --- | --- |
| Customers waiting on day 10 who return documents | 46.4% | 49.4% | Monthly |
| Files never flagged incomplete | 31.4% | 36.4% | Monthly |
| Customers waiting on day 14 with a follow-up record between day 10 and day 21 | 2.0% | 95% | Weekly |
| Closed applications with a recorded reason | 0% in the log | 90% | Weekly |
| Days from application to loan | Average 18.1, median 14.8 | Average 17.7. Set the median goal after test 1 | Monthly |
| Applications that go ahead | 54.7% | 55.6% | Monthly |
| Applications refused by the bank | 11.9% | Watch only, no goal | Monthly |
| Complaints about messages or calls | Not known | No increase | Weekly |

## Risks

| Risk | Chance | Impact | Response |
| --- | --- | --- | --- |
| The new contact does not change what customers do, or lowers the result | Medium | High | Controlled test first. No rollout below a measured gain of 2.1 points |
| A plan with a small true gain passes the test | Medium | Medium | Check returned documents every month after the rollout |
| Customers who return documents do not get a loan | Medium | High | Track loans and refusals in both groups, not only documents |
| Extra customers have a higher credit risk | Medium | High | Same credit rules for everyone. Compare refusals and late payments between the groups |
| Customers see the messages as pressure to borrow | Low | High | Every message offers a way to stop. Legal checks the text |
| Staff do not record reasons | Medium | Medium | The system does not close a call record without a reason |
| The bank already sends emails that the log does not show | Medium | Medium | Confirm in month 1, before the test design is final |
| The 2016 process has changed | High | Medium | Run the same SQL on the latest 12 months before the start |

# 2. Findings

[Back to README](README.md)

| # | Finding | Evidence |
| --- | --- | --- |
| 1 | 89% of cancelled applications have an offer but no documents | Measured |
| 2 | Follow-up records almost stop after the first week | Measured. The log does not show whether the customer was reached |
| 3 | Customers who return documents late still go ahead | Measured |
| 4 | Missing documents go with more time and staff effort | Strong link, cause not tested |
| 5 | More offers on the first day do not go with more loans | Measured. No clear difference |
| 6 | Online customers go ahead equally often for any offer up to day 4 | Measured. No clear difference |
| 7 | Follow-up records almost stopped in late November, but the results stayed almost the same | Before and after comparison. A link, not a cause |

## 1. 89% of cancelled applications have an offer but no documents

SQL: [04_cancelled_and_refused.sql](sql/04_cancelled_and_refused.sql)

![Cancelled and refused applications by stage](images/cancelled_and_refused.png)

| Last stage reached | Cancelled | Share | Refused by the bank | Share |
| --- | --- | --- | --- | --- |
| Before an offer | 110 | 1% | 37 | 1% |
| After an offer, no documents returned | **9,307** | **89%** | 132 | 4% |
| After documents were returned | 1,014 | 10% | 3,583 | 95% |
| **Total** | **10,431** | **100%** | **3,752** | **100%** |

- **The two groups are different problems.** Customers are cancelled mostly before they send documents. The bank refuses customers mostly after it checks their documents.
- **The opportunity is the cancelled group only.** Refusals are credit decisions. This project does not try to change them.
- **The problem is larger online.** 33.5% of online applications are cancelled after an offer with no documents, against 22.3% of applications through staff. Part of this gap comes from limit raises, which all go through staff. For new credit only, it is 33.5% against 24.4%.
- **The problem does not follow busy months.** Applications vary from 2,068 to 3,085 a month. The share cancelled stays between 31% and 35% in every month.

## 2. Follow-up records almost stop after the first week

SQL: [05_contact_after_the_offer.sql](sql/05_contact_after_the_offer.sql)

![Follow-up records after the offer](images/contact_gap.png)

A follow-up is a staff work record. The process owner describes this step as a call, a few days after the offer, to remind the customer ([ProM forum](https://promforum.win.tue.nl/discussion/755/brief-event-descriptions)). The record does not show whether staff reached the customer.

- The system cancelled 7,932 customers who had an offer and returned no documents. That is 85% of the 9,307. In 7,909 cases, it happened 30 days after the last offer.
- Staff cancelled the other 1,375, mostly earlier. The process owner says that some customers call to stop the application. The log does not show how many.
- Their last follow-up record is on day 4.8 on average (median 4.0). The log then shows no follow-up record for 27.2 days on average (median 26.8).
- 894 of them have no follow-up record at all. 843 of these received their offer from 21 November 2016, when the records almost stop ([finding 7](#7-follow-up-records-almost-stopped-in-late-november-but-the-results-stayed-almost-the-same)).
- 12,020 customers were still waiting on day 14. Only 2.0% of them have a follow-up record between day 10 and day 21. 6.6% received a new offer from staff in that period. Together, 8.3% have one or the other.

**What counts as a follow-up?** Nearly every offer creates a work record within one minute of being sent. I count a record only if it starts at least 30 minutes after the offer. With a rule of 15 or 60 minutes, the results stay the same. The query `follow_up_rule_test` in SQL 05 has the full test.

The counts leave out the 98 applications that were still open when the log ends.

## 3. Customers who return documents late still go ahead

SQL: [05_contact_after_the_offer.sql](sql/05_contact_after_the_offer.sql)

| Documents returned | Applications | Went ahead |
| --- | --- | --- |
| Within 5 days | 3,477 | 79.9% |
| 5 to 10 days | 11,139 | 79.7% |
| 10 to 20 days | 5,467 | 77.7% |
| After 20 days | 1,742 | 76.2% |

A late file is almost as likely to become a loan as an early one. A late customer is therefore still worth contacting.

**Limit.** The table covers only customers who did return documents. Customers who need a reminder may give a lower result.

## 4. Missing documents go with more time and staff effort

SQL: [07_missing_documents.sql](sql/07_missing_documents.sql)

![Missing documents](images/missing_documents.png)

| Requests for missing documents | Loans | Average days | Median days | Average staff minutes | Median staff minutes |
| --- | --- | --- | --- | --- | --- |
| 0 | 4,581 | 13.0 | 11.1 | 29.5 | 21.2 |
| 1 | 7,666 | 17.1 | 14.6 | 43.9 | 32.0 |
| 2 | 3,471 | 22.4 | 19.5 | 60.4 | 45.9 |
| 3 or more | 1,510 | 28.9 | 25.4 | 87.6 | 67.6 |

- 69% of returned files are flagged incomplete at least once. 26% are flagged two or more times.
- The other 31% are never flagged. This group includes 2,227 files that the bank refused. Of the loans that went ahead, 27% were never flagged.
- Files for "Remaining debt home" loans have the most requests: 2.0 per file, against 0.9 for car loans. But they are only 5% of all requests.
- Car, home improvement and loan takeover hold 71% of all requests. The checklist should start there.

**What happens to these files**

| Requests for missing documents | Files returned | Went ahead | Cancelled | Refused by the bank |
| --- | --- | --- | --- | --- |
| 0 | 6,867 | 66.7% | 0.9% | 32.4% |
| 1 | 9,298 | 82.4% | 6.8% | 10.8% |
| 2 | 3,952 | 87.8% | 5.7% | 6.4% |
| 3 or more | 1,708 | 88.4% | 5.7% | 5.9% |

- **Files with a request are cancelled more often.** 6.4% of files with one or more requests are cancelled, against 0.9% of files with none.
- **They still go ahead more often.** 82% to 88% go ahead, against 67% of files with no request, because the bank refuses far fewer of them.
- **Possible reason, not tested:** the bank may refuse weak files before it asks for more documents. The log cannot confirm this.

## 5. More offers on the first day do not go with more loans

SQL: [08_offers.sql](sql/08_offers.sql)

![Offers](images/offers.png)

The simple view is misleading. Customers with three or more offers go ahead in 64% of cases, against 53% with one offer. But extra offers made later go to customers who are still in contact with the bank.

The fair comparison uses only the number of offers on the first day, for new credit:

| Channel | One offer | Two or more offers | Difference | 95% range |
| --- | --- | --- | --- | --- |
| Online | 49.7% went ahead | 48.8% went ahead | -0.8 points | -2.7 to 1.0 |
| Through staff | 61.4% went ahead | 59.4% went ahead | -2.0 points | -5.0 to 1.0 |

Both ranges include zero, so the log shows no clear difference. Limit raises are left out, because they all go through staff and go ahead more often.

## 6. Online customers go ahead equally often for any offer up to day 4

SQL: [08_offers.sql](sql/08_offers.sql)

| Time to first offer, online customers | Customers | Went ahead |
| --- | --- | --- |
| Under 1 day | 7,458 | 50.6% |
| 1 to 2 days | 6,575 | 50.5% |
| 2 to 4 days | 4,261 | 49.7% |
| 4 days or more | 2,026 | 42.1% |

Offers after day 4 go with a lower success rate. They are 10% of online offers, so the bank should watch them but not start there.

## 7. Follow-up records almost stopped in late November, but the results stayed almost the same

SQL: [05_contact_after_the_offer.sql](sql/05_contact_after_the_offer.sql)

I looked at customers who had not returned documents after 7 days. For offers sent in the four weeks before 21 November 2016, 97% to 99% of them have a follow-up record in week 1. For offers sent from 21 November, about 1% have one. The change happens within one week, so it is a change in the process or in the way staff record it.

This gives a before and after comparison:

| All offers sent | 1 September to 20 November | 21 November to 31 December | Difference | 95% range |
| --- | --- | --- | --- | --- |
| Offers | 7,744 | 3,301 | | |
| Documents returned within 7 days | 30.0% | 25.3% | -4.7 points | -6.5 to -2.9 |
| Documents returned | 69.8% | 69.5% | -0.3 points | -2.2 to 1.6 |
| Went ahead | 54.9% | 54.4% | -0.5 points | -2.5 to 1.6 |

Fewer documents came back in the first week. In the end, almost the same share of customers returned documents and got a loan.

**This is a link, not a cause.** There are three reasons:

- **The log does not show what changed.** Staff may have stopped the calls, or recorded them in another way.
- **The period is different.** The second period includes December and the holidays.
- **A record is not a conversation.** The log does not show whether staff reached the customer.

**What it means for the plan.** The log gives no evidence that more follow-ups lead to more loans. For this reason, the contact plan starts as a [controlled test](04_test_and_rollout.md) with two groups chosen at random. The test counts all returned documents, not only the early ones.

## Check against published reports

Other teams studied the same log in 2017. Their reports are on the [BPI Challenge page](https://ais.win.tue.nl/bpi/2017/challenge.html). I compared my results with three of them.

| Point | Published result | My result |
| --- | --- | --- |
| Cancelled with an offer and no documents | 9,307 (Rodrigues et al.) | The same |
| Days from application to loan | Average 18.1, median 14.8 (Rodrigues et al.) | The same |
| Share of time waiting for the customer | About half of 22 days (KPMG) | Up to 76% of 18.1 days |
| Calls after the offer, for customers who returned documents | 2 on average (KPMG) | 1.9 with all records, 0.9 with my 30-minute rule |
| Two or more offers made close together | 65% choose an offer, against 69% with one offer (KPMG) | No clear difference in loans |
| Time to first offer | Offers within 4 days may lower cancellations by 5% to 10% (Povalyaeva et al.) | Online: 36.4% cancelled with an offer in 4 days or less, 41.4% after that |

**Why the waiting share is different.** KPMG used all applications and counted open work items as time at the bank. An open work item can also wait for the customer. I used only loans that went ahead, and the status of the application. Both methods show that the customer side is at least about half of the time.

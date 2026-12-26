# Process Performance Analysis and Redesign

*Case: the loan process of a Dutch bank. This is an independent project on public data. The process log is real: 31,509 loan applications in 2016, with 1.2 million recorded steps. All estimates are my own and are marked as estimates. I have not worked for this bank.*

**Start here:** [Findings](02_findings.md) · [New process](03_new_process.md) · [Test and rollout](04_test_and_rollout.md) · [SQL](sql)

## The business question

Where does the process lose customers and time, and what should change?

**Short answer**

- **Customers are lost after the offer.** 89% of cancelled applications have an offer, but no documents came back.
- **Time is lost in waiting for the customer.** This is up to 76% of the time for a loan: 13.8 of 18.1 days on average.
- **What to change first.** Test a personal checklist and a contact plan until day 27. Send one complete request for missing documents, and record why customers stop.

## Results in 2016

| Outcome | Applications | Share |
| --- | --- | --- |
| Loan went ahead | 17,228 | 54.7% |
| Cancelled | 10,431 | 33.1% |
| Refused by the bank | 3,752 | 11.9% |
| Still open when the log ends | 98 | 0.3% |

The time from application to loan is 18.1 days on average (median 14.8). The main totals match [published reports](02_findings.md#check-against-published-reports) on the same log.

This project looks at the cancelled applications and at the time lost in the process. Refusals are credit decisions, so they are not part of it.

## Power BI report

The report has two pages with four filters each: channel, loan goal, application type and month. [Open the PDF](powerbi/loan_process_report.pdf), download the [Power BI file](powerbi/loan_process_report.pbix) or see [how it is built](powerbi/README.md).

![Power BI page: Where are applications cancelled?](images/power_bi_cancellations.png)

![Power BI page: Where does the time go?](images/power_bi_time.png)

## The main issues

**1. Most cancelled applications have an offer but no documents.** 9,307 customers got an offer, returned no documents and were cancelled. That is 89% of all cancelled applications. The problem is larger online: 33.5% of online applications end this way, against 22.3% of applications through staff. For new credit only, the gap is 33.5% against 24.4%.

![Cancelled and refused applications by stage](images/cancelled_and_refused.png)

**2. Staff usually follow up once in the first week. After that, the log shows almost no follow-up records.** Of the 12,020 customers still waiting on day 14, only 2% have a follow-up record between day 10 and day 21, and 7% received a new offer in that period. The system cancels most of the open applications 30 days after the last offer. When documents do come back, 79% of applications go ahead.

![Follow-up records after the offer](images/contact_gap.png)

**3. Many files come back incomplete, and these files take longer.** 69% of returned files are flagged incomplete at least once. A loan with no request for missing documents takes 13.0 days on average (median 11.1). A loan with three or more requests takes 28.9 days (median 25.4).

**4. Up to 76% of the time for a loan is waiting for the customer.** The true share may be lower, because documents may also have waited at the bank before the first check.

**5. The log does not show why customers stop.** It has 10,431 cancellations and no reason for any of them.

## Improvement areas

| Issue | Evidence | Proposed change | How to measure it |
| --- | --- | --- | --- |
| Customers get an offer but return no documents | 89% of cancelled applications. Only 2% of waiting customers have a follow-up record between day 10 and day 21 | **Test first:** a contact plan with messages on day 2, 10, 21 and 27, and calls on day 4 and 14 | Customers waiting on day 10 who return documents. Today: 46.4% |
| Offers close after 30 days with no choice for the customer | The system cancelled 7,909 customers with no documents 30 days after their last offer | **Test first:** the customer can keep the offer open for 14 more days | Offers kept open that go ahead |
| Files come back incomplete | 69% of returned files are flagged at least once | **Test first:** a personal checklist with the offer | Files never flagged incomplete. Today: 31.4% |
| Staff ask for missing documents more than once | 23,055 requests in one year. 26% of files are flagged two or more times. The log does not show if staff asked in parts or if the customer sent the wrong document | **Recommended:** one complete request per file. Check a sample of these files first | Requests per file |
| The log does not show why customers stop | No reason for any of the 10,431 cancellations | **Recommended:** staff record a reason on every call | Closed applications with a recorded reason. Today: 0% |
| The log cannot show the exact waiting time at the bank | The log shows when staff registered documents, not when they arrived | **Recommended:** store the date when each document arrives | Documents with an arrival date |

The checklist and the contact plan start as two [controlled tests](04_test_and_rollout.md). The contact plan is rolled out only if the test measures a gain of 2.1 points or more in returned documents, and loans are not lower than in the other group.

## The new process

![New process](images/new_process_map.png)

## Ideas the data does not support

| Idea | What the data shows |
| --- | --- |
| Make more offers per customer | Customers with three or more offers go ahead more often (64% against 53%). But later offers go to customers who are still in contact. Two or more offers on the first day show no clear difference: 49% against 50% online, and 59% against 61% through staff (new credit) |
| Send the first offer faster | For online customers, the result is the same up to day 4 (50%) |
| Do more of today's first follow-up | For offers sent from 21 November 2016, follow-up records almost stop. The share of customers who returned documents stayed almost the same: 69.5% against 69.8% before. This is a link, not a cause |
| Automate the document check (AI) | **Not recommended yet.** The data does not show that uploading is the problem. All requests for missing documents use about 5,500 staff hours a year, including the second check of the file (estimate). A 20% cut saves about 1,100 hours, or 5% of all staff time (estimate). Test the checklist first |

## Files

| File | Contents |
| --- | --- |
| [01_current_process.md](01_current_process.md) | Today's process map, time per stage and staff time |
| [02_findings.md](02_findings.md) | Seven findings, each with its SQL query and the strength of the evidence, and a check against published reports |
| [03_new_process.md](03_new_process.md) | Changes, contact plan, roles, rules to check, and where AI should and should not be used |
| [04_test_and_rollout.md](04_test_and_rollout.md) | Two controlled tests, decision rule, rollout plan, KPIs and risks |
| [sql](sql) | Eleven files: tables, data checks, analysis, Power BI tables and a monthly KPI view. The [SQL guide](sql/README.md) explains the order and the shared rules |
| [powerbi](powerbi) | Two-page Power BI report as a Power BI file and as PDF, with its tables, 22 DAX measures and colour theme |
| [data](data) | Source, credit, steps to load the source file, field list and what each status means |
| [appendix_business_case.md](appendix_business_case.md) | Extra: a first estimate of the value |
| [Excel model](model/loan_process_business_case.xlsx) | Supporting material: test size and the calculations behind the appendix |

## Methods and tools

| Area | What I used |
| --- | --- |
| Process analysis | As-is and to-be process maps, time per stage, waiting time by owner, rework analysis |
| SQL (PostgreSQL) | CTEs, window functions, medians, a recursive CTE, lateral joins, conditional aggregation, a reusable KPI view, data quality checks |
| Power BI | Data model with four tables, 22 DAX measures, two report pages. All 22 measures match SQL |
| Test design | Controlled tests with random groups, sample size, power, decision rule |
| Tools | PostgreSQL, Power BI, Python, Excel |

## How the data was loaded

A Python script loaded the source file into four PostgreSQL tables. The SQL files then run in number order, and all 20 checks in files 02, 03 and 11 pass. The script and the database are not in this repository. [data/README.md](data/README.md) explains how to load the source file step by step with any tool.

## Limits

- **One bank, one year.** The log covers applications from 2016. The bank may have changed its process since then.
- **Links are not proof of cause.** The log shows what goes together. Only the tests can show what the changes do.
- **A follow-up is a work record, not a confirmed call.** The log does not show whether staff reached the customer. Automatic emails or letters may be missing.
- **The follow-up records change in late 2016.** They almost stop for offers sent from 21 November. Calls may have stopped, or staff may have recorded them in another way. The log cannot show which.
- **No reason for a cancellation.** The log shows which account recorded it, not whether the customer asked for it.
- **Customer waiting time is an upper limit.** The log shows when staff registered documents, not when they arrived.
- **No customer number.** In this project, one customer means one application. A cancelled customer may have applied again later. The log cannot show this.

## Indicative business case

This is a first estimate, and a finance team must confirm it. In the base case, the checklist and the contact plan bring 288 more loans a year and are worth more than they cost over five years (estimate). In the low case, they cost more than they bring (estimate). The result depends most on how many more customers return documents. The automatic document check costs more than it brings in both cases (estimate). The [appendix](appendix_business_case.md) shows the calculation and every input.

## Data source, credit and licence

**Credit.** The creator and rights-holder of the source data is Boudewijn van Dongen.

Boudewijn van Dongen (2017): BPI Challenge 2017. 4TU.ResearchData. https://doi.org/10.4121/uuid:5f3067df-f10b-45da-b98b-86ae4c7a310b

**If you share this data further, you must include the same credit.** This applies to the source data and to the tables made from it. It is a condition in Article 4a of the [4TU conditions of use](https://data.4tu.nl/articles/_/12721292/1).

**Non-commercial use only.** The source data and the tables made from it, including the files in [powerbi/data](powerbi/data), may be used for non-commercial purposes only (Article 4b).

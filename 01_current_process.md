# 1. The current process

[Back to README](README.md) · SQL: [06_waiting_time.sql](sql/06_waiting_time.sql), [09_staff_time.sql](sql/09_staff_time.sql)

## How a loan application works today

![Current process](images/current_process_map.png)

1. **Apply.** 65% of customers apply online. Staff enter the other 35%.
2. **Offer.** Staff call the customer to complete the application. Then they prepare one or more offers and send them.
3. **Follow-up.** Staff usually record one follow-up, on day 3 to day 5 after the offer. The log does not show whether they reached the customer. For offers sent from 21 November 2016, these records almost stop ([finding 7](02_findings.md)).
4. **Documents.** The customer returns the signed offer and documents, such as proof of income.
5. **Check.** Staff check the file. If something is missing, they ask the customer and check again.
6. **Decision.** The loan goes ahead or the bank refuses it. If no documents come back, the system cancels most applications 30 days after the last offer.

## Results in 2016

| Outcome | Applications | Share | Average days | Median days |
| --- | --- | --- | --- | --- |
| Loan went ahead | 17,228 | 54.7% | 18.1 | 14.8 |
| Cancelled | 10,431 | 33.1% | 29.9 | 31.6 |
| Refused by the bank | 3,752 | 11.9% | 16.7 | 14.1 |
| Still open when the log ends | 98 | 0.3% | | |

The system account recorded 7,953 of the cancellations and staff recorded 2,478. The log does not show whether the customer asked for them.

The share of loans that went ahead stayed between 52% and 57% in every month. No single month explains the result.

## Where the time goes

![Time per stage](images/time_by_stage.png)

| Stage | Waiting for | Average days | Median days | Share of time |
| --- | --- | --- | --- | --- |
| Prepare the offer | Bank | 1.4 | 0.9 | 8% |
| Wait for documents | Customer | 9.7 | 7.7 | 54% |
| Check documents | Bank | 2.9 | 2.2 | 16% |
| Wait for missing documents | Customer | 4.1 | 1.0 | 22% |
| **Whole process** | | **18.1** | **14.8** | **100%** |

These are the 17,228 loans that went ahead. Averages add up to the total. Medians do not.

**Up to 76% of the time is waiting for the customer, and the true share may be lower.** That is 13.8 days on average (median 10.2). The log shows when staff registered documents, not when they arrived. Documents may also have waited at the bank before the first check.

The log shows 4.3 days at the bank on average (median 3.7). The true figure may be higher, for the same reason. To measure it, the bank must store the date when each document arrives.

**The share depends on what is counted.** The first wait for documents alone is 54% of the time. With the wait for missing documents, it is 76%.

## Staff time

Staff used about 20,400 hours on these applications. That equals about 13 full-time jobs, if one job is 1,600 hours a year (estimate).

| Work | Hours | Share |
| --- | --- | --- |
| Check documents and decide | 8,152 | 40% |
| Complete the application and make the offer | 5,174 | 25% |
| Call about missing documents | 3,331 | 16% |
| Follow up after the offer | 3,210 | 16% |
| Fraud checks and new requests | 506 | 2% |

| Outcome | Average staff minutes per application | Median |
| --- | --- | --- |
| Loan went ahead | 47.2 | 33.5 |
| Cancelled | 21.3 | 14.0 |
| Refused by the bank | 49.0 | 34.4 |

The calls about missing documents use 3,331 hours. With the second check of the file, each request adds about 14.4 minutes, or about 5,500 hours a year (estimate).

I measured work from each start or resume to the next record of the same work item. Sessions longer than 120 minutes are cut to 120, because the item was probably left open. With a limit of 60 minutes the total is about 19,200 hours, and with 240 minutes it is about 22,000.

The log has 149 accounts. One of them, User_1, is the system. The other 148 are staff.

# Data

[Back to README](../README.md)

## Source, credit and licence

Boudewijn van Dongen (2017): BPI Challenge 2017. 4TU.ResearchData. https://doi.org/10.4121/uuid:5f3067df-f10b-45da-b98b-86ae4c7a310b

The log comes from the loan process of a Dutch financial institution. It holds all applications filed in 2016 and what happened to them until 1 February 2017. Staff names are replaced with numbers.

- **Credit:** the creator and rights-holder is Boudewijn van Dongen. Anyone who shares the data further, or the tables made from it, must include the same credit (Article 4a of the [4TU conditions of use](https://data.4tu.nl/articles/_/12721292/1)).
- **Use:** the data and the tables made from it are for non-commercial use only (Article 4b).

## How to load the source file

The source file and my Python script are not in this repository. You can load the file with any tool that reads XML. The result is one PostgreSQL database with four tables.

**1. Download the file.** Open the [dataset page](https://doi.org/10.4121/uuid:5f3067df-f10b-45da-b98b-86ae4c7a310b) and download `BPI Challenge 2017.xes.gz` (30 MB).

**2. Check the file.** Its MD5 checksum must be `10b37a2f78e870d78406198403ff13d2`. On Windows, run this in the folder with the file:

```
certutil -hashfile "BPI Challenge 2017.xes.gz" MD5
```

**3. Create the empty tables.** Run [01_create_tables.sql](../sql/01_create_tables.sql) in an empty PostgreSQL database.

**4. Read the file.** It is a compressed XES file, which is an XML format for process logs. Each `<trace>` is one application. Its own fields come first, followed by one `<event>` for each step. This is a shortened example:

```xml
<trace>
  <string key="concept:name" value="Application_652823628"/>
  <string key="ApplicationType" value="New credit"/>
  <string key="LoanGoal" value="Existing loan takeover"/>
  <float key="RequestedAmount" value="20000.0"/>
  <event>
    <string key="concept:name" value="O_Create Offer"/>
    <string key="lifecycle:transition" value="complete"/>
    <string key="org:resource" value="User_52"/>
    <date key="time:timestamp" value="2016-01-02T11:29:03.994Z"/>
    <string key="EventID" value="Offer_148581083"/>
    <float key="OfferedAmount" value="20000.0"/>
    ...
  </event>
</trace>
```

Read one `<trace>` at a time, because the unpacked file is large. The keys can come in any order, so find each field by its key. Skip the text before the first `<trace>`.

**5. Fill the tables in this order:** staff, applications, offers, process_steps. They are in the schema `raw`.

| Table | One row for each | Column | Source field |
| --- | --- | --- | --- |
| staff | Different value of `org:resource` | staff_id | `org:resource` |
| | | is_system | True for `User_1`, false for all others |
| applications | `<trace>` | application_id | `concept:name` of the trace |
| | | application_type | `ApplicationType` |
| | | loan_goal | `LoanGoal`, cleaned as shown below |
| | | requested_amount | `RequestedAmount` |
| offers | `<event>` named `O_Create Offer` | offer_id | `EventID` |
| | | application_id | `concept:name` of the trace |
| | | created_at | `time:timestamp` |
| | | created_by | `org:resource` |
| | | offered_amount | `OfferedAmount` |
| | | first_withdrawal_amount | `FirstWithdrawalAmount` |
| | | monthly_payment | `MonthlyCost` |
| | | number_of_payments | `NumberOfTerms` |
| | | credit_score | `CreditScore`, empty if 0 |
| | | is_selected | True if `Selected` is true, false if not |
| process_steps | `<event>` | step_id | 1, 2, 3 and so on, in the order of the file |
| | | application_id | `concept:name` of the trace |
| | | offer_id | `OfferID`. For `O_Create Offer`, use `EventID`. Empty if there is no offer |
| | | step_name | `concept:name` of the event |
| | | step_event | `lifecycle:transition` |
| | | staff_id | `org:resource` |
| | | step_time | `time:timestamp` |

**6. Compare the row counts.**

| Table | Rows |
| --- | --- |
| staff | 149 |
| applications | 31,509 |
| offers | 42,995 |
| process_steps | 1,202,267 |

**7. Run the other SQL files in number order.** They need PostgreSQL 14 or later. File [02_data_checks.sql](../sql/02_data_checks.sql) runs 12 checks on the loaded data. File 03 builds the shared tables that files 04 to 11 use, and runs 5 checks on them. File 11 runs 3 checks on the monthly totals. Every line must read OK. The [SQL guide](../sql/README.md) explains each file.

No source rows were removed. The finished database is about 250 MB.

## Changes made during the load

- Two loan goal names are cleaned: "Not speficied" becomes "Not specified", and "Other, see explanation" becomes "Other".
- 27,735 credit scores of 0 are stored as empty. I read 0 as "no score recorded". The analysis does not use this field.
- 3,080 requested amounts of 0 are kept. I read 0 as "no amount given". The analysis does not use this field.
- Times stay in UTC. The letter T becomes a space and the letter Z is removed, so that all times have one simple form: `2016-01-02T11:29:03.994Z` becomes `2016-01-02 11:29:03.994`.

## Tables

![Data model](../images/data_model.png)

The diagram shows the main fields. The staff table has 149 accounts: 148 staff members and one system account, User_1. User_1 never starts a work item. It records online applications and the automatic cancellations on day 30.

## What each status means

The dataset page has no description of the statuses. The process owner described most of them on the ProM forum in 2017: [application statuses and calls](https://promforum.win.tue.nl/discussion/755/brief-event-descriptions), [offers](https://promforum.win.tue.nl/discussion/753/offer-activities). The last column shows where each meaning comes from.

| Status in the log | Meaning | Source |
| --- | --- | --- |
| A_Submitted | The customer applied on the website. Applications started by the bank skip this status | Process owner |
| A_Concept | A first automatic check is done. Staff then call the customer to complete the application | Process owner |
| A_Accepted | The application is complete and the bank can make an offer | Process owner |
| O_Sent | Staff sent the offer, by mail or online. The log has two types, "mail and online" and "online only" (about 5% of offers sent). I count both | Process owner. Counting both is my choice |
| A_Complete | The offers are sent. The bank waits for the signed offer and the documents, such as a payslip and ID | Process owner |
| A_Validating | The bank has received the offer and documents and checks them. I read the time as the moment staff registered them | Process owner. The time is my reading |
| O_Returned | The customer returned the signed offer. It is recorded together with A_Validating, so I use A_Validating as the date | Process owner. The date is my choice |
| A_Incomplete | Documents are missing or not correct. The customer must send more | Process owner |
| A_Pending | All documents are in and the result is positive. The loan is final and the customer is paid | Process owner |
| A_Denied | The bank refuses, because the application does not fit its rules | Process owner |
| A_Cancelled | The customer never sent documents, or called to say the loan is not needed. The log does not show which of the two | Process owner |
| W_Handle leads | First automatic check of an online application | Process owner |
| W_Complete application | Staff call the customer to complete the application | Process owner |
| W_Call after offers | Staff call the customer a few days after the offer to remind them. The record does not show whether staff reached the customer | Process owner. The limit is my reading |
| W_Call incomplete files | Staff ask the customer for missing documents | My reading |

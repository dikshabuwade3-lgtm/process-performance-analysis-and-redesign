# 3. The new process

[Back to README](README.md) · Test and rollout: [04_test_and_rollout.md](04_test_and_rollout.md)

![New process](images/new_process_map.png)

**Stage 1** changes the contact, the checklist and the requests. The checklist and the contact plan start as controlled tests, so half of the customers stay in the current process. **Stage 2** is the upload page with an automatic check. It is not recommended yet, so it is only a dashed option on the map.

## What changes

| Problem today | Change | Stage | How it is measured |
| --- | --- | --- | --- |
| 69% of returned files are flagged incomplete at least once | Personal checklist with the offer, based on loan goal and application type | 1 | Files never flagged incomplete |
| Almost no follow-up records after the first week | Contact plan until day 27 | 1 | Documents returned after day 10 |
| The log does not show why customers stop | Staff record a reason on every call | 1 | Share of closed applications with a reason |
| Applications close 30 days after the last offer, with no choice for the customer | The day 27 message lets the customer keep the offer open for 14 more days in one step | 1 | Offers kept open that go ahead |
| Staff ask for missing documents more than once | One complete request per file | 1 | Requests per file |
| Customers learn about missing documents only after staff check the file | Upload page with an automatic check | 2 | Time from upload to first request |

## Contact plan after the offer

| Day | Contact | Content | Done by | Tested in |
| --- | --- | --- | --- | --- |
| 0 | Offer and checklist | The offer, the exact documents needed and how to send them | System | Test 1 |
| 2 | Message | Reminder of the checklist | System | Test 1 |
| 4 | Call | Help with documents. Reason recorded | Staff (today's call) | Not tested. All customers get it |
| 10 | Message | Documents still missing, with two choices: continue or stop | System | Test 2 |
| 14 | Call | Ask what is stopping the customer. Reason recorded | Staff (new call) | Test 2 |
| 21 | Message | The offer closes in 9 days | System | Test 2 |
| 27 | Message | The offer closes in 3 days. You can keep it open for 14 more days | System | Test 2 |

The call on day 4 is in the log for most of 2016. From 21 November 2016 the records almost stop. The bank confirms in month 1 whether staff still make this call.

On day 30 the system closes the offer, as it does today, unless the customer has kept it open. A new offer starts a new period of 30 days, also as today.

All contact stops when the customer returns documents, declines the offer or asks for no more messages. Customers can choose email or text message. Privacy and Legal check the messages and the 14 extra days before the start. The section [Rules to check first](#rules-to-check-first) lists the main points.

**Reasons to record:** went to another lender, no longer needs the loan, amount or monthly payment does not fit, documents are hard to get, sending documents is difficult, needs more time, no answer.

## Who does what

R = does the work, A = accountable, C = gives input, I = is informed.

| Activity | Head of Lending | Loan operations | Data and analytics | IT | Privacy and Legal |
| --- | --- | --- | --- | --- | --- |
| Decide on each stage | A | C | C | C | C |
| Write checklists by loan goal | I | A, R | C | I | C |
| Run the contact plan | I | A, R | C | R | C |
| Record call reasons | I | A, R | C | I | I |
| Design and read the tests | A | C | R | I | C |
| KPI report (weekly and monthly) | I | C | A, R | I | I |
| Build the upload page and automatic check (stage 2) | A | C | C | R | C |

## Rules to check first

This is a list for Privacy and Legal, not legal advice.

| Rule | What it means for this process |
| --- | --- |
| Revised EU Consumer Credit Directive, [(EU) 2023/2225](https://eur-lex.europa.eu/eli/dir/2023/2225/oj). It applies from 20 November 2026 | No credit without the customer's request and clear agreement (Article 17). If the credit check uses automated processing, the customer can ask for a review by a person (Article 18) |
| The Dutch law for this directive | On 18 December 2026 it was [still in the Senate](https://www.eerstekamer.nl/wetsvoorstel/36924_implementatiewet_herziene). Check the final text before the start |
| GDPR, Article 22 | A person makes every decision to refuse a customer |
| Dutch rules on advertising by email and text message | A reminder about an open application may count as service or as advertising. This matters most for the day 27 message, because it offers more time |

## Where AI should and should not be used

| Use | Decision | Reason |
| --- | --- | --- |
| Check that uploaded documents are complete and readable | Not recommended yet | The data does not show that uploading is the problem. All requests for missing documents use about 5,500 staff hours a year (estimate: 23,055 requests x 14.4 minutes). A 20% cut saves about 1,100 hours, or 5% of all staff time (estimate). Test the checklist first |
| Sort call reasons into groups | Not needed yet | A fixed list of seven reasons is enough at this volume |
| Predict which customers will not reply | Later | The first test needs a random choice of customers. Its data can train a model afterwards |
| Decide who gets a loan | No | Credit scoring of people is a high-risk use under Annex III of the EU AI Act. These rules [apply from 2 December 2027](https://fpf.org/blog/the-ai-act-implementation-timeline-what-changes-under-the-ai-omnibus). The problem in this process is contact and documents, not credit decisions |

**Another option for stage 2.** The bank could collect income data directly from official sources, with the customer's permission. The customer would then have fewer documents to send. The 2016 log cannot show the effect. The bank compares this option with the upload page in month 11, unless it already does this today.

If stage 2 goes ahead, these controls apply:

- The check only answers "is every document here and readable?". It never refuses a customer.
- For the first 8 weeks, staff check every file as well. The two results are compared.
- The check goes live only if it misses a missing document in fewer than 2% of files.
- After that, staff check a random 5% of files every week.
- Customers can always ask for help from a person.

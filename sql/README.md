# SQL guide

[Back to README](../README.md)

Eleven files, written for PostgreSQL. They run in number order.

| Layer | Files | What they do |
| --- | --- | --- |
| Load | [01](01_create_tables.sql) | Creates the four source tables |
| Check | [02](02_data_checks.sql) | Compares row counts with the source file and tests eight data rules |
| Build | [03](03_analysis_tables.sql) | Builds the shared tables, then tests them with five rules |
| Analyse | [04](04_cancelled_and_refused.sql), [05](05_contact_after_the_offer.sql), [06](06_waiting_time.sql), [07](07_missing_documents.sql), [08](08_offers.sql), [09](09_staff_time.sql) | One file per business topic. The files do not depend on each other |
| Report | [10](10_power_bi_tables.sql), [11](11_monthly_kpis.sql) | Exports the Power BI tables and builds the monthly KPI view |

## Schemas

The database has two schemas. A schema works like a folder for tables.

| Schema | What it holds | Tables and views |
| --- | --- | --- |
| `raw` | Original data from the source file. The analysis never changes it | `staff`, `applications`, `offers`, `process_steps` |
| `analytics` | Everything built from `raw`. Files 03 and 11 can rebuild it at any time | `settings`, `work_sessions`, `application_dates`, `follow_ups`, `application_summary`, `stage_times`, `monthly_kpis` |

Every query uses the full name, such as `raw.offers`, so the origin of the data is always clear.

## Shared tables

File 03 defines each business rule once. Files 04 to 11 read these tables.

| Table | One row per | Main use |
| --- | --- | --- |
| `settings` | One row in total | The limits: 30 minutes for a follow-up, 120 minutes for a work session |
| `application_dates` | Application | Date of each milestone and the final status |
| `application_summary` | Application | Dates, outcome, counts and durations. Most queries read this table |
| `follow_ups` | Follow-up record | Staff work on an open offer |
| `work_sessions` | Work session | Staff time per work item, in seconds |
| `stage_times` | Application and stage | Days per stage, and who the process waits for |

The function `analytics.to_days` turns a length of time into a number of days. All day counts use it.

## Main rules

| Rule | Definition | Column or table |
| --- | --- | --- |
| Outcome | Went ahead, Refused by bank, Cancelled or Still open, from the final status | `outcome` |
| Cancelled with no documents | Cancelled after an offer was sent, with no documents registered | `is_cancelled_no_documents` |
| Follow-up | A staff work record that starts 30 minutes or more after the offer, before documents arrive or the application ends | `follow_ups` |
| Days waiting | Days from the first offer until documents arrive or the application ends | `days_waiting` |
| Staff minutes | Time from the start or resume of a work item to its next record, up to 120 minutes | `staff_minutes` |

## Run the queries

1. Open the SQL editor of the database.
2. Run files 01 to 03 once, and load the data after file 01. The tables stay in the database.
3. Copy any query from files 04 to 11 into the editor and run it. Each query works on its own.

File 01 does not replace tables that already hold data. File 03 replaces all tables in `analytics`, and also removes the view `monthly_kpis`. Run file 11 after it to create the view again.

## Use with new data

1. Load the new rows into the four tables in `raw`.
2. Change the expected row counts in `source_row_counts` (file 02) to match the new source file.
3. Run files 02, 03 and 11. Every check must show OK.
4. Run `SELECT * FROM analytics.monthly_kpis ORDER BY month`.

A month is the month of application. Recent months still have open applications, so their percentages change until those applications close. The queries on 21 November 2016 in file 05 are a one-time comparison.

## Style

- Each file starts with its purpose, the tables it reads and the tables it creates.
- Each query has a name and a line that says what one row is.
- CTEs split long queries into named steps. A comment explains a step only where the code does not show the reason.
- Keywords are in capitals and names are in snake_case, with four spaces per indent and lines up to 120 characters.
- SQLFluff checks these rules. The settings are in [.sqlfluff](../.sqlfluff). Run `sqlfluff lint sql` from the main folder.
- Counts with a condition use `COUNT(*) FILTER (WHERE ...)`. Medians use `PERCENTILE_CONT(0.5)`.

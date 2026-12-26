# Power BI tables and measures

[Back to README](../README.md)

The report has two pages. [Open the PDF](loan_process_report.pdf).

| Page | Contents |
| --- | --- |
| Where are applications cancelled? | Five cards, applications by month and outcome, cancelled applications by last stage, outcome by channel |
| Where does the time go? | Six cards, average days per loan by process stage, days to loan by requests for missing documents |

Both pages have four filters: channel, loan goal, application type and month.

**Check against SQL:** all 22 measures match the SQL results after rounding, with no filters selected. The query [check_measures.dax](check_measures.dax) shows each result next to its expected value. The pages show 13 of the 22 measures. The others support these or answer more detailed questions.

| File | Contents |
| --- | --- |
| [loan_process_report.pbix](loan_process_report.pbix) | The report. Opens in Power BI Desktop with the data included. To refresh the data, first change the three file paths in the data source settings |
| [loan_process_report.pdf](loan_process_report.pdf) | The two report pages |
| [data/applications.csv](data/applications.csv) | 31,509 rows, one per application |
| [data/stage_times.csv](data/stage_times.csv) | 99,673 rows, one per application and stage |
| [data/offers.csv](data/offers.csv) | 42,995 rows, one per offer |
| [data/expected_values.csv](data/expected_values.csv) | 22 results from SQL to check the report against |
| [measures.dax](measures.dax) | 22 measures, a column for the last stage reached and a calendar table |
| [check_measures.dax](check_measures.dax) | Query that compares all 22 measures with SQL |
| [theme.json](theme.json) | Report colours and fonts |

The tables hold no names and no staff numbers. Applications have the case number from the public log.

## Data model

| From (one) | To (many) | Field |
| --- | --- | --- |
| applications | stage_times | application_key |
| applications | offers | application_key |
| Calendar | applications | Date to application_date |

All relationships filter in one direction, from the "one" side to the "many" side.

## Names on the cards

| Card | Measure |
| --- | --- |
| Total applications | Applications |
| Loan conversion rate | Went ahead % |
| Cancellation rate | Cancelled % |
| Refusal rate | Refused by the bank % |
| Cancelled, no documents | Cancelled after offer with no documents |
| Avg. and Median days to loan | Average and Median days to loan |
| Avg. and Median customer wait | Average and Median days waiting for customer (upper limit) |
| First-time complete | Files never flagged incomplete % |
| Total staff hours | Staff hours |

## How to read the measures

- **Cancelled and refused are separate.** Use the cancelled measures for the opportunity.
- **Customer waiting time is an upper limit.** Documents may have waited at the bank before the first check.
- **Offers sent counts applications.** It is the number of applications with at least one offer sent (31,362), not the number of offers.
- **Show the median next to each average.** Averages of the stages add up to the total. Medians do not.

## Source, credit and licence

The tables come from [sql/10_power_bi_tables.sql](../sql/10_power_bi_tables.sql). They are made from this dataset:

Boudewijn van Dongen (2017): BPI Challenge 2017. 4TU.ResearchData. https://doi.org/10.4121/uuid:5f3067df-f10b-45da-b98b-86ae4c7a310b

- **Credit:** the creator and rights-holder is Boudewijn van Dongen. Anyone who shares these tables further must include the same credit (Article 4a of the [4TU conditions of use](https://data.4tu.nl/articles/_/12721292/1)).
- **Use:** these tables are for non-commercial use only (Article 4b).

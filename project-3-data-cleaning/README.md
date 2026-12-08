# Project 3: Cleaning a messy customer export

Synthetic data. Every name, email and phone number here was generated for this project.

## The problem

`raw_customers.csv` is a customer export from a CRM that three people typed into over two years. As it stands it cannot be counted:

- 60 rows, but only 49 different customers. 5 rows are exact copies and 4 are the same person saved again with a new ID.
- 2 rows have no email and no phone, so nobody can contact those customers.
- 20 different spellings for 12 cities (`Cairo`, `cairo`, `CAIRO`, `Cairo `).
- Sign-up dates in 5 formats (`2024-05-17`, `17/05/2024`, `2024/05/17`, `17-05-2024`, `May 17, 2024`).
- Phones in 5 shapes (`+201001234567`, `0100 123 4567`, `00201001234567`, `201001234567`), and 8 rows where the leading zero was lost, so the phone reads `1121-878-650`.
- 13 different spellings for 3 plans (`Premium`, `premium`, `PREM`, `bas`, `bus`).
- Fees stored as text: `EGP 250`, `250.00`, 3 blank cells, and 3 with a minus sign in front.
- 9 different spellings for 3 statuses (`Active`, `ACTIVE`, `active `, `actve`, `cancelled`, `SUSPENDED`).
- 3 last-login values that cannot be real: `0000-00-00`, `N/A`, and one dated a month before the customer signed up.

## Files in this folder

| File | What it is |
| --- | --- |
| `raw_customers.csv` | 60 rows, exactly as exported. |
| `clean_customers.csv` | 49 rows, one per customer, ready for analysis. |
| `clean_customers.py` | The cleaning script: reads the raw file, applies the 12 rules below, writes the clean file and prints the report. |

To run the script, put it next to the two CSV files and run `python3 clean_customers.py`. It uses only the Python standard library, so there is nothing to install.

## Cleaning rules

The count is how many rows each rule affected, out of the 58 rows that had an email or a phone. The script prints these same numbers when it runs.

| # | Rule | Rows affected |
| --- | --- | --- |
| 1 | Remove rows with no email and no phone | 2 |
| 2 | Trim spaces in names and fix capitalisation | 22 |
| 3 | Lowercase emails and remove spaces | 17 |
| 4 | Rewrite every phone as +20 and 10 digits | 21 |
| 5 | Rewrite every date as YYYY-MM-DD | 16 |
| 6 | Fix city spelling | 20 |
| 7 | Map plan names to Basic, Premium, Business | 15 |
| 8 | Turn monthly_fee into a number | 17 |
| 9 | Map status to Active, Cancelled, Suspended | 10 |
| 10 | Empty login dates that cannot be real | 8 |
| 11 | Remove exact duplicate rows | 5 |
| 12 | Remove the same customer saved twice, keeping the earliest sign-up | 4 |

Two rules need a fixed list to work:

- Plan prices: Basic 150 EGP, Premium 250 EGP, Business 450 EGP. Blank fees are filled from this table.
- Cities: the 12 cities the company works in. Anything else is a spelling of one of them.

Dates with the year last are read day/month/year, so `17/05/2024` is 17 May 2024.

## Before and after

| Measure | Count |
| --- | --- |
| Rows in the raw file | 60 |
| Rows with no email and no phone (removed) | 2 |
| Exact duplicate rows (removed) | 5 |
| Same customer saved twice (removed) | 4 |
| Rows in the clean file | 49 |
| Blank cells filled | 3 |
| Cells with a wrong value or wrong format fixed | 143 |

One row can need several fixes, so the last two lines add up to 146 changes, not to 49 rows. The 146 is what the script prints as the total; 3 of those changes filled a blank, and the other 143 replaced a wrong value or a wrong format.

## What the mess would have done to a report

1. **The customer count would be 22% too high.** A row count says 60 customers. The file holds 49. Anyone reporting "we have 60 customers" would overstate the base by 11 rows.
2. **The active customer count would come out wrong in both directions.** Filtering `status = "Active"` on the file returns 42 rows, and 42 is not the answer either way: 4 of those rows are copies of another row, so a de-duplicated count would say 38, and 8 customers who are active are spelled `ACTIVE`, `active`, `actve` or `Active ` so the filter skips them. The real number is 40. A filter, a pivot table or a COUNTIF gives a number that looks finished and is wrong.
3. **Monthly revenue would come out 3,550 EGP too low.** Adding the fee column in the exported file for the 49 customers gives 10,200 EGP. The real total is 13,750 EGP. Three things go wrong at once: 4 cells read `EGP 150`, `EGP 250` or `EGP 450` and are text, so they add nothing (1,000 EGP); 3 cells are blank (850 EGP); and 3 cells start with a minus sign, so they subtract instead of add (1,700 EGP).

## How it was cleaned

The script follows the 12 rules in order:

1. Read `raw_customers.csv`.
2. Drop the rows with no email and no phone.
3. Trim spaces and fix name capitalisation.
4. Lowercase emails and remove spaces.
5. Rewrite every phone as `+20` plus 10 digits.
6. Read every date and write it back as `YYYY-MM-DD`.
7. Replace each city, plan and status with its fixed value.
8. Turn the fee into a number, remove minus signs, and fill blanks from the plan price.
9. Empty last-login dates that cannot be real.
10. Remove exact duplicate rows.
11. Remove the same customer saved twice, keeping the earliest sign-up.
12. Sort by customer ID and write `clean_customers.csv`.

## Check

- 49 rows in `clean_customers.csv`, 49 different emails and 49 different customer IDs.
- Every phone starts with `+20` and has 10 digits after it.
- Every date is `YYYY-MM-DD`.
- Every fee is a whole number.
- Running the script again on `raw_customers.csv` writes the same `clean_customers.csv`, byte for byte.

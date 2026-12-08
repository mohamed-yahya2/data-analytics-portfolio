# Branch activation performance (synthetic project)

## The question

Which branches miss their monthly activation target, and does the time a customer waits at the counter move with the result?

## Files in this folder

| File | What it is |
| --- | --- |
| `data.csv` | The 48 rows I worked from: 12 branches in 4 regions, 4 months (July to October 2026). |
| `branch_activation.xlsx` | The workbook. Six sheets: Data, By region, By month, By wait group, Checks and Notes. Every summary number is a formula on the Data sheet, and the workbook holds two charts and the correlation check. |
| `chart-attainment-by-region.png` | Attainment by region as a picture, for anyone who does not open the workbook. |
| `chart-attainment-by-month.png` | Attainment by month. |
| `chart-wait-vs-attainment.png` | One dot per branch-month: average wait against attainment. |

## About the data

This data is synthetic. I built it myself to look like a branch network: 12 branches in 4 regions, 4 months (July to October 2026), 48 rows. It is not data from any employer and it contains no real customer or staff record.

| Column | What it means |
| --- | --- |
| branch | Branch name |
| region | Region the branch belongs to |
| month | Month of the record, as YYYY-MM |
| target_activations | Activation target set for that branch that month |
| actual_activations | Activations completed that month |
| staff_count | Staff working on activations at that branch |
| avg_wait_minutes | Average customer wait at the counter, in minutes |
| complaints | Service complaints logged that month |

## How I built the workbook

1. Opened `data.csv` in Excel (Data, then From Text/CSV, comma separated) and pasted it into the sheet called Data.
2. Added a column, attainment = actual_activations / target_activations, shown as a percentage. It is a formula, so it follows the data.
3. Built the By region sheet with SUMIF, AVERAGEIF and COUNTIF on the Data sheet. I used totals (sum of actual / sum of target) instead of averaging the monthly percentages, so the bigger branches count for more.
4. Built the By month sheet the same way, grouped by month.
5. Built the By wait group sheet with COUNTIFS and SUMIFS to count the branch-months in each wait band.
6. Added two charts to the sheets (attainment by region, attainment by month) and one scatter chart of wait against attainment.
7. Added a Checks sheet with a CORREL formula for the correlation between wait and attainment, so that number is calculated in the file and not typed.

The Notes sheet in the workbook says the same thing, and it also says how to build the two summary tables as pivot tables if you prefer that: region or month in Rows, and Target, Actual and Average of avg_wait_minutes in Values.

## Results

### By region

| Region | Branch-months | Target | Actual | Attainment | Avg wait (min) |
| --- | --- | --- | --- | --- | --- |
| Cairo | 12 | 3,480 | 3,539 | 101.7% | 8.9 |
| Alexandria | 12 | 2,710 | 2,599 | 95.9% | 10.3 |
| Delta | 12 | 2,830 | 2,514 | 88.8% | 13.1 |
| Upper Egypt | 12 | 2,460 | 2,014 | 81.9% | 17.5 |
| Network | 48 | 11,480 | 10,666 | 92.9% | 12.5 |

### By month

| Month | Target | Actual | Attainment | Avg wait (min) |
| --- | --- | --- | --- | --- |
| 2026-07 | 2,670 | 2,373 | 88.9% | 13.8 |
| 2026-08 | 2,800 | 2,561 | 91.5% | 12.9 |
| 2026-09 | 2,930 | 2,759 | 94.2% | 12.0 |
| 2026-10 | 3,080 | 2,973 | 96.5% | 11.2 |

### By wait time

| Average wait | Branch-months | Attainment |
| --- | --- | --- |
| 10 minutes or less | 17 | 101.7% |
| 11 to 14 minutes | 17 | 90.9% |
| 15 minutes or more | 14 | 81.3% |

## What I found

1. The network finished 7.1 points under target (10,666 of 11,480). The shortfall is not spread evenly: Cairo beat target at 101.7% while Upper Egypt reached 81.9%, a gap of 19.8 points.
2. Attainment improved every month, from 88.9% in July to 96.5% in October, while the average wait fell from 13.8 to 11.2 minutes. Targets rose 15.4% over the same period, so the gain came from more activations, not an easier target.
3. Wait time and attainment move together in this data. Branch-months where customers waited 10 minutes or less reached 101.7% of target; those waiting 15 minutes or more reached 81.3%. The correlation between the two columns is -0.973, and the Checks sheet has that formula so anyone can recalculate it. This is a link, not proof that the wait is the cause: a branch with a long wait may also have fewer staff on the counter, more documents per customer or a busier queue, and this file cannot separate those.
4. Sohag is the clearest case: 76.4% of target, a 19.5-minute average wait and 51 complaints, the worst of the 12 branches on all three. Maadi shows the other side: 109.8% of target with a 6.5-minute average wait.

## Limits

- The data is synthetic and I built it myself. That is why the link between wait and attainment is so clean (-0.973). Real branch data is messier: two branches with the same average wait can sit 10 points apart for reasons this file does not record. The scatter chart shows how tidy the line is; real data would look more like a cloud.
- 48 rows is small: 12 branches, 4 months. One bad month at one branch moves its region.
- The file has no queue length, no documents per customer and no customer satisfaction score, so it cannot say why a branch is slow.
- Attainment mixes the target and the result. A branch that beats a low target is not necessarily the best branch.
- Complaints are counted, not weighted by how serious they are.

## What I would do next

- Give Sohag, Qena and Assiut peak-hour counter cover or an appointment slot, then check their wait and attainment again after four weeks.
- Compare how Maadi splits work at the counter (queue, documents, activation) with how Sohag does it.
- Add activations per staff member, queue length and a customer satisfaction score, to test whether speed or staffing drives the result.

## Tools

Excel for the workbook (formulas, charts, CORREL), and Python to draw the three PNG copies of the charts from `data.csv`. The same result in SQL is a GROUP BY region with SUM(actual_activations) / SUM(target_activations). In Tableau: region on columns, attainment as a calculated field, wait time on colour.

Every number above comes from `data.csv` and can be recalculated in `branch_activation.xlsx`.

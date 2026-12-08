# Branch activation performance (synthetic project)

## The question

Which branches miss their monthly activation target, and does the time a customer waits at the counter explain it?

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

## Steps

1. Opened data.csv in Excel (Data, then From Text/CSV, comma separated).
2. Added a column: attainment = actual_activations / target_activations, shown as a percentage.
3. Checked the totals: 11,480 target and 10,666 actual, so the network finished at 92.9%.
4. Pivot 1: region in rows, with sum of target, sum of actual and average wait. Attainment is sum of actual / sum of target.
5. Pivot 2: month in rows, with the same values, to see the trend.
6. Grouped the rows by wait time (10 minutes or less, 11 to 14, 15 or more) and compared attainment in each group.

I used totals (sum of actual / sum of target) instead of averaging the monthly percentages, so the bigger branches count for more.

## Results

### By region

| Region | Branches | Target | Actual | Attainment | Avg wait (min) |
| --- | --- | --- | --- | --- | --- |
| Cairo | 3 | 3,480 | 3,539 | 101.7% | 8.9 |
| Alexandria | 3 | 2,710 | 2,599 | 95.9% | 10.3 |
| Delta | 3 | 2,830 | 2,514 | 88.8% | 13.1 |
| Upper Egypt | 3 | 2,460 | 2,014 | 81.9% | 17.5 |
| Network | 12 | 11,480 | 10,666 | 92.9% | 12.5 |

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
3. Wait time moves with the result. Branch-months where customers waited 10 minutes or less reached 101.7% of target; those waiting 15 minutes or more reached 81.3%.
4. Sohag is the clearest case: 76.4% of target, a 19.5-minute average wait and 51 complaints, the worst of the 12 branches on all three. Maadi shows the other side: 109.8% of target with a 6.5-minute average wait.

## What I would do next

- Give Sohag, Qena and Assiut peak-hour counter cover or an appointment slot, then check their wait and attainment again after four weeks.
- Compare how Maadi splits work at the counter (queue, documents, activation) with how Sohag does it.
- Add activations per staff member and a customer satisfaction score, to test whether speed or staffing drives the result.

## Tools

Excel for the pivots. The same result in SQL is a GROUP BY region with SUM(actual_activations) / SUM(target_activations). In Tableau: region on columns, attainment as a calculated field, wait time on colour.

Every number above comes from data.csv in this folder.

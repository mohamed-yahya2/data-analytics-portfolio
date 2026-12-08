# Project 2: Customer complaints, analysed with SQL

## The question
Which complaints come up most, which ones take longest to fix, and which branches need help first?

This is the second step after Project 1. Project 1 compared branches against a target. This one reads a list of complaint tickets and answers the question with SQL: group, filter, count and join.

## About the data
The data is synthetic (made up). It is modelled on how a customer-service operation tracks complaints. It contains no employer records and no customer records. There are no real names, branches or numbers in it.

There are 48 tickets in `complaints.csv`, from 6 branches over 3 months (Sep to Nov 2026).

## Files in this folder

| File | What it is |
| --- | --- |
| `complaints.csv` | The 48 tickets, one row per ticket. |
| `complaints.sql` | The whole project in SQL: it creates the two tables, loads the data, and holds the five queries with a comment above each one. |
| `complaints.db` | A SQLite database built by running `complaints.sql`. Open it in DB Browser for SQLite, or query it with the sqlite3 command line. |

The `.sql` file makes two tables. `complaints` holds the tickets. `branches` holds the 6 branches with their region and staff count, so a query can group the tickets by region.

## Column dictionary
| Column | Meaning |
| --- | --- |
| ticket_id | Ticket number, T01 to T48 |
| month | Month the complaint was logged (YYYY-MM) |
| branch | Branch A to Branch F |
| channel | How the customer complained: Branch visit, Phone or App |
| category | Type of complaint (5 types) |
| days_open | Days from logging to closing. For an Open ticket, days waiting so far |
| status | Closed or Open |

## Steps
1. Put `complaints.csv` into a free SQLite tool (DB Browser for SQLite), or build the database from the SQL file: `sqlite3 complaints.db < complaints.sql`.
2. Check the data: 48 rows, no empty cells, and status is only Closed or Open.
3. Run the five queries in `complaints.sql`, one at a time.
4. Read each result and write what a branch manager would do about it.

## Result 1: Which complaints are most common?
```sql
SELECT category,
       COUNT(*) AS tickets,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM complaints), 0) AS pct_of_all
FROM complaints
GROUP BY category
ORDER BY tickets DESC;
```
| category | tickets | pct_of_all |
| --- | --- | --- |
| Card not activated | 25 | 52 |
| Payment not recorded | 11 | 23 |
| Wallet transfer failed | 5 | 10 |
| Long wait at counter | 4 | 8 |
| Staff behaviour | 3 | 6 |

## Result 2: Which complaints take longest to close?
Only closed tickets are counted here. Open tickets are not finished, so their days would be unfair.
```sql
SELECT category,
       COUNT(*) AS closed_tickets,
       ROUND(AVG(days_open), 1) AS avg_days_to_close
FROM complaints
WHERE status = 'Closed'
GROUP BY category
ORDER BY avg_days_to_close DESC;
```
| category | closed_tickets | avg_days_to_close |
| --- | --- | --- |
| Payment not recorded | 9 | 10.1 |
| Wallet transfer failed | 4 | 6.0 |
| Staff behaviour | 3 | 5.7 |
| Card not activated | 20 | 4.5 |
| Long wait at counter | 1 | 3.0 |

## Result 3: Which branches have the most complaints?
```sql
SELECT branch,
       COUNT(*) AS tickets,
       SUM(CASE WHEN category = 'Card not activated' THEN 1 ELSE 0 END) AS card_tickets,
       SUM(CASE WHEN status = 'Open' THEN 1 ELSE 0 END) AS still_open
FROM complaints
GROUP BY branch
ORDER BY tickets DESC, branch;
```
| branch | tickets | card_tickets | still_open |
| --- | --- | --- | --- |
| Branch A | 11 | 9 | 2 |
| Branch D | 11 | 7 | 2 |
| Branch F | 8 | 3 | 1 |
| Branch B | 6 | 1 | 2 |
| Branch C | 6 | 3 | 2 |
| Branch E | 6 | 2 | 2 |

## Result 4: How many open tickets are stuck?
```sql
SELECT COUNT(*) AS open_over_10_days
FROM complaints
WHERE status = 'Open' AND days_open > 10;
```
| open_over_10_days |
| --- |
| 9 |

## Result 5: Complaints by region
The complaints table only knows the branch name. The branch list holds the region, so this query joins the two tables on the branch name. Branch A and Branch E are both in Cairo, so their tickets are added together here.
```sql
SELECT b.region,
       COUNT(c.ticket_id) AS tickets,
       SUM(CASE WHEN c.status = 'Open' THEN 1 ELSE 0 END) AS still_open
FROM complaints c
JOIN branches b ON b.branch = c.branch
GROUP BY b.region
ORDER BY tickets DESC;
```
| region | tickets | still_open |
| --- | --- | --- |
| Cairo | 17 | 4 |
| Delta | 14 | 3 |
| Upper Egypt | 11 | 2 |
| Alexandria | 6 | 2 |

## Findings
1. **Card not activated is half of all complaints.** It is 25 of 48 tickets (52%). Branch A and Branch D have 16 of those 25. Start there with staff coaching on activation.
2. **Payment not recorded is the slowest to fix.** It takes 10.1 days to close on average. Card activation takes 4.5 days. A customer who paid and sees nothing recorded is waiting twice as long, so this needs a faster route to the finance team.
3. **9 of the 11 open tickets are older than 10 days.** These are the customers to call this week.
4. **Branch A and Branch D each have 11 tickets, the most of any branch.** Branches B, C and E have 6 each. Branch A and D should get the first branch visit.
5. **Cairo region carries the most tickets (17) because it has two branches in the list.** Per branch it is not worse than Delta (14 tickets over two branches), so a regional number alone would hide which counter to visit. The branch table is the one to act on.

## Limits
- 48 tickets is a small sample. It shows how to ask the question, not a real result.
- Categories with very few closed tickets (Long wait at counter has only 1) should not be trusted on their own.
- The percentages are rounded, so they may not add up to exactly 100.
- The data is synthetic, so the findings are an example of the method.
- The branch list is 6 rows I wrote by hand, with region and staff count only. With a real branch table I could divide tickets by footfall, which would say more than a raw count.

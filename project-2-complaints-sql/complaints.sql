-- Customer complaints, September to November 2026.
-- Two tables: the 48 complaint tickets, and a short branch list with the
-- region and staff count for each branch.
--
-- How to run it:
--   sqlite3 complaints.db < complaints.sql
-- or open complaints.db in DB Browser for SQLite and run one query at a time.

DROP TABLE IF EXISTS complaints;
CREATE TABLE complaints (
    ticket_id  TEXT PRIMARY KEY,
    month      TEXT,
    branch     TEXT,
    channel    TEXT,
    category   TEXT,
    days_open  INTEGER,
    status     TEXT
);

INSERT INTO complaints (ticket_id, month, branch, channel, category, days_open, status) VALUES
    ('T01', '2026-09', 'Branch A', 'Phone', 'Card not activated', 5, 'Closed'),
    ('T02', '2026-09', 'Branch A', 'Phone', 'Card not activated', 6, 'Closed'),
    ('T03', '2026-09', 'Branch A', 'App', 'Card not activated', 5, 'Closed'),
    ('T04', '2026-09', 'Branch A', 'Branch visit', 'Card not activated', 16, 'Open'),
    ('T05', '2026-09', 'Branch A', 'Branch visit', 'Card not activated', 4, 'Closed'),
    ('T06', '2026-09', 'Branch A', 'Phone', 'Payment not recorded', 9, 'Closed'),
    ('T07', '2026-09', 'Branch B', 'Branch visit', 'Payment not recorded', 12, 'Open'),
    ('T08', '2026-09', 'Branch B', 'App', 'Wallet transfer failed', 7, 'Closed'),
    ('T09', '2026-09', 'Branch C', 'Branch visit', 'Staff behaviour', 5, 'Closed'),
    ('T10', '2026-09', 'Branch D', 'App', 'Wallet transfer failed', 7, 'Closed'),
    ('T11', '2026-09', 'Branch D', 'App', 'Card not activated', 4, 'Closed'),
    ('T12', '2026-09', 'Branch D', 'Branch visit', 'Staff behaviour', 3, 'Closed'),
    ('T13', '2026-09', 'Branch D', 'Branch visit', 'Long wait at counter', 14, 'Open'),
    ('T14', '2026-09', 'Branch D', 'Branch visit', 'Card not activated', 2, 'Closed'),
    ('T15', '2026-09', 'Branch D', 'Branch visit', 'Card not activated', 5, 'Closed'),
    ('T16', '2026-09', 'Branch E', 'Branch visit', 'Card not activated', 2, 'Closed'),
    ('T17', '2026-09', 'Branch E', 'Phone', 'Card not activated', 6, 'Closed'),
    ('T18', '2026-09', 'Branch F', 'Phone', 'Payment not recorded', 14, 'Closed'),
    ('T19', '2026-10', 'Branch B', 'Phone', 'Card not activated', 6, 'Closed'),
    ('T20', '2026-10', 'Branch B', 'Phone', 'Payment not recorded', 10, 'Closed'),
    ('T21', '2026-10', 'Branch C', 'Branch visit', 'Card not activated', 19, 'Open'),
    ('T22', '2026-10', 'Branch D', 'Phone', 'Card not activated', 5, 'Closed'),
    ('T23', '2026-10', 'Branch E', 'App', 'Wallet transfer failed', 4, 'Closed'),
    ('T24', '2026-10', 'Branch F', 'App', 'Card not activated', 5, 'Closed'),
    ('T25', '2026-10', 'Branch F', 'Branch visit', 'Payment not recorded', 18, 'Open'),
    ('T26', '2026-10', 'Branch F', 'Branch visit', 'Card not activated', 5, 'Closed'),
    ('T27', '2026-10', 'Branch F', 'Branch visit', 'Payment not recorded', 12, 'Closed'),
    ('T28', '2026-11', 'Branch A', 'App', 'Card not activated', 2, 'Closed'),
    ('T29', '2026-11', 'Branch A', 'App', 'Card not activated', 10, 'Open'),
    ('T30', '2026-11', 'Branch A', 'Branch visit', 'Payment not recorded', 9, 'Closed'),
    ('T31', '2026-11', 'Branch A', 'Phone', 'Card not activated', 6, 'Closed'),
    ('T32', '2026-11', 'Branch A', 'Phone', 'Card not activated', 5, 'Closed'),
    ('T33', '2026-11', 'Branch B', 'Branch visit', 'Long wait at counter', 14, 'Open'),
    ('T34', '2026-11', 'Branch B', 'Branch visit', 'Long wait at counter', 3, 'Closed'),
    ('T35', '2026-11', 'Branch C', 'App', 'Wallet transfer failed', 6, 'Closed'),
    ('T36', '2026-11', 'Branch C', 'Phone', 'Card not activated', 18, 'Open'),
    ('T37', '2026-11', 'Branch C', 'App', 'Card not activated', 3, 'Closed'),
    ('T38', '2026-11', 'Branch C', 'Phone', 'Payment not recorded', 8, 'Closed'),
    ('T39', '2026-11', 'Branch D', 'Phone', 'Payment not recorded', 8, 'Closed'),
    ('T40', '2026-11', 'Branch D', 'Branch visit', 'Card not activated', 10, 'Open'),
    ('T41', '2026-11', 'Branch D', 'Branch visit', 'Card not activated', 5, 'Closed'),
    ('T42', '2026-11', 'Branch D', 'App', 'Card not activated', 2, 'Closed'),
    ('T43', '2026-11', 'Branch E', 'App', 'Wallet transfer failed', 15, 'Open'),
    ('T44', '2026-11', 'Branch E', 'Phone', 'Payment not recorded', 11, 'Closed'),
    ('T45', '2026-11', 'Branch E', 'Branch visit', 'Long wait at counter', 15, 'Open'),
    ('T46', '2026-11', 'Branch F', 'Branch visit', 'Payment not recorded', 10, 'Closed'),
    ('T47', '2026-11', 'Branch F', 'App', 'Card not activated', 7, 'Closed'),
    ('T48', '2026-11', 'Branch F', 'Phone', 'Staff behaviour', 9, 'Closed');

-- The branch list. Small on purpose: it lets a query group the tickets by
-- region, which the complaints table does not know about.
DROP TABLE IF EXISTS branches;
CREATE TABLE branches (
    branch       TEXT PRIMARY KEY,
    region       TEXT,
    staff_count  INTEGER
);

INSERT INTO branches (branch, region, staff_count) VALUES
    ('Branch A', 'Cairo', 9),
    ('Branch B', 'Alexandria', 7),
    ('Branch C', 'Delta', 6),
    ('Branch D', 'Upper Egypt', 8),
    ('Branch E', 'Cairo', 7),
    ('Branch F', 'Delta', 6);

-- ---------------------------------------------------------------------------
-- Query 1: which complaints are most common?
-- ---------------------------------------------------------------------------
SELECT category,
       COUNT(*) AS tickets,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM complaints), 0) AS pct_of_all
FROM complaints
GROUP BY category
ORDER BY tickets DESC;

-- ---------------------------------------------------------------------------
-- Query 2: which complaints take longest to close?
-- Open tickets are left out: they are not finished yet, so their days would
-- be counted unfairly.
-- ---------------------------------------------------------------------------
SELECT category,
       COUNT(*) AS closed_tickets,
       ROUND(AVG(days_open), 1) AS avg_days_to_close
FROM complaints
WHERE status = 'Closed'
GROUP BY category
ORDER BY avg_days_to_close DESC;

-- ---------------------------------------------------------------------------
-- Query 3: which branches have the most complaints?
-- ---------------------------------------------------------------------------
SELECT branch,
       COUNT(*) AS tickets,
       SUM(CASE WHEN category = 'Card not activated' THEN 1 ELSE 0 END) AS card_tickets,
       SUM(CASE WHEN status = 'Open' THEN 1 ELSE 0 END) AS still_open
FROM complaints
GROUP BY branch
ORDER BY tickets DESC, branch;

-- ---------------------------------------------------------------------------
-- Query 4: how many open tickets are stuck?
-- ---------------------------------------------------------------------------
SELECT COUNT(*) AS open_over_10_days
FROM complaints
WHERE status = 'Open' AND days_open > 10;

-- ---------------------------------------------------------------------------
-- Query 5: complaints by region.
-- The complaints table only knows the branch name, so this query joins it to
-- the branches table to get the region.
-- ---------------------------------------------------------------------------
SELECT b.region,
       COUNT(c.ticket_id) AS tickets,
       SUM(CASE WHEN c.status = 'Open' THEN 1 ELSE 0 END) AS still_open
FROM complaints c
JOIN branches b ON b.branch = c.branch
GROUP BY b.region
ORDER BY tickets DESC;

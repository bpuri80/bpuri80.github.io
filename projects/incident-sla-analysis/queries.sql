-- Incident & SLA analysis queries
-- Table: incidents (loaded from incidents.csv)
-- Written in ANSI-style SQL. Date functions shown for SQLite (used by run_queries.py).
-- SQL Server equivalents are noted in comments.

-- Q1. Overall SLA compliance and average resolution time
SELECT COUNT(*)                                                   AS total_incidents,
       ROUND(100.0 * SUM(CASE WHEN resolution_hours <= sla_hours THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_met_pct,
       ROUND(AVG(resolution_hours), 1)                            AS avg_resolution_hrs
FROM incidents;

-- Q2. SLA compliance by priority
SELECT priority,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * SUM(CASE WHEN resolution_hours <= sla_hours THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_met_pct,
       ROUND(AVG(resolution_hours), 1)                            AS avg_hrs
FROM incidents
GROUP BY priority
ORDER BY priority;

-- Q3. Applications ranked by volume, with SLA and reopen rate (window function)
SELECT application,
       COUNT(*)                                                   AS incidents,
       ROUND(100.0 * SUM(CASE WHEN resolution_hours <= sla_hours THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_met_pct,
       ROUND(100.0 * SUM(reopened) / COUNT(*), 1)                 AS reopen_pct,
       RANK() OVER (ORDER BY COUNT(*) DESC)                       AS volume_rank
FROM incidents
GROUP BY application
ORDER BY volume_rank;

-- Q4. GxP vs non-GxP: does compliance overhead slow resolution?
SELECT CASE WHEN is_gxp = 1 THEN 'GxP' ELSE 'Non-GxP' END         AS scope,
       COUNT(*)                                                   AS incidents,
       ROUND(AVG(resolution_hours * 1.0 / sla_hours), 2)          AS avg_sla_consumed,
       ROUND(100.0 * SUM(CASE WHEN resolution_hours <= sla_hours THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_met_pct
FROM incidents
GROUP BY is_gxp;

-- Q5. Monthly trend with month-over-month change (CTE + LAG)
-- SQL Server: FORMAT(opened_at,'yyyy-MM') or DATEFROMPARTS(YEAR(),MONTH(),1)
WITH monthly AS (
    SELECT SUBSTR(opened_at, 1, 7) AS month,
           COUNT(*)                AS incidents
    FROM incidents
    GROUP BY SUBSTR(opened_at, 1, 7)
)
SELECT month,
       incidents,
       LAG(incidents) OVER (ORDER BY month)                       AS prev_month,
       ROUND(100.0 * (incidents - LAG(incidents) OVER (ORDER BY month))
             / LAG(incidents) OVER (ORDER BY month), 1)           AS mom_change_pct
FROM monthly
ORDER BY month;

-- Q6. Top root causes per application (top 2 each, ROW_NUMBER)
WITH ranked AS (
    SELECT application, root_cause, COUNT(*) AS cnt,
           ROW_NUMBER() OVER (PARTITION BY application ORDER BY COUNT(*) DESC) AS rn
    FROM incidents
    GROUP BY application, root_cause
)
SELECT application, root_cause, cnt
FROM ranked
WHERE rn <= 2
ORDER BY application, rn;

-- Q7. Assignment group performance
SELECT assignment_group,
       COUNT(*)                                                   AS incidents,
       ROUND(AVG(resolution_hours), 1)                            AS avg_hrs,
       ROUND(100.0 * SUM(CASE WHEN resolution_hours <= sla_hours THEN 1 ELSE 0 END) / COUNT(*), 1) AS sla_met_pct
FROM incidents
GROUP BY assignment_group
ORDER BY sla_met_pct;

-- Q8. Recurring-problem candidates: app + root cause with high volume
-- (feeds Problem Management / RCA backlog)
SELECT application, root_cause, COUNT(*) AS incidents,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)         AS pct_of_all
FROM incidents
GROUP BY application, root_cause
HAVING COUNT(*) >= 40
ORDER BY incidents DESC
LIMIT 10;   -- SQL Server: SELECT TOP 10 ...


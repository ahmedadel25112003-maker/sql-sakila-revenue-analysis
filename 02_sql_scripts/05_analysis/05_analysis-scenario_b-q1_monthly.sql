-- 05_analysis/scenario_b/q1_monthly.sql
-- Q1 (Scenario B, supplementary): all months kept, partial months flagged,
-- month-over-month change blocked across the data gap

USE sakila;

WITH monthly AS (
    SELECT month_start,
           COUNT(*)    AS payments_count,
           SUM(amount) AS revenue
    FROM v_payment_details
    GROUP BY month_start
)
SELECT month_start,
       payments_count,
       revenue,
       CASE
           WHEN month_start IN ('2005-05-01', '2006-02-01') THEN 'partial'
           ELSE 'full'
       END AS month_status,
       SUM(revenue) OVER (
           ORDER BY month_start
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total,
       CASE
           WHEN ADDDATE(LAG(month_start) OVER (ORDER BY month_start), 31) >= month_start
           THEN revenue - LAG(revenue) OVER (ORDER BY month_start)
       END AS change_vs_prev
FROM monthly
ORDER BY month_start;

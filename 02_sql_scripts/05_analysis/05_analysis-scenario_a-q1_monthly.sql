-- 05_analysis/q1_monthly_scenario_a.sql
-- Q1 (Scenario A, official): continuous months only, 2005-05 to 2005-08
-- 2005-05 is partial, so the June vs May change is affected by it

USE sakila;

WITH monthly AS (
    SELECT month_start,
           COUNT(*)    AS payments_count,
           SUM(amount) AS revenue
    FROM v_payment_details
    WHERE payment_date < '2005-09-01'
    GROUP BY month_start
)
SELECT month_start,
       payments_count,
       revenue,
       SUM(revenue) OVER (
           ORDER BY month_start
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total,
       LAG(revenue) OVER (ORDER BY month_start)           AS previous_month,
       revenue - LAG(revenue) OVER (ORDER BY month_start) AS change_amount
FROM monthly
ORDER BY month_start;

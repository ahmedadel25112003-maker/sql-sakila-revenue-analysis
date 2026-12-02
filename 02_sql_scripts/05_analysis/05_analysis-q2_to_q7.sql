-- 05_analysis/q2_to_q7.sql
-- Shared by both scenarios: Q2-Q7 use the full dataset

USE sakila;

-- ---------------------------------------------------------
-- Q2: Payments and revenue by rental status
-- ---------------------------------------------------------
SELECT rental_status,
       COUNT(*)                                                  AS payments_count,
       SUM(amount)                                               AS revenue,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 2)    AS revenue_pct
FROM v_payment_details
GROUP BY rental_status
ORDER BY rental_status;
-- ---------------------------------------------------------
-- Q3: Top customers by revenue (and customers with no payments)
-- ---------------------------------------------------------
SELECT customer_id,
       customer_name,
       COUNT(*)    AS payments_count,
       SUM(amount) AS revenue
FROM v_payment_details
GROUP BY customer_id, customer_name
ORDER BY revenue DESC, customer_id
LIMIT 10;

-- Anti-join: customers with no payments (expected: 0)
SELECT COUNT(*) AS customers_without_payments
FROM customer AS c
LEFT JOIN payment AS p ON p.customer_id = c.customer_id
WHERE p.payment_id IS NULL;

-- ---------------------------------------------------------
-- Q4: Film ranking by revenue within each category
-- Payments without a rental (no category) are excluded here
-- ---------------------------------------------------------
WITH film_revenue AS (
    SELECT category,
           film_id,
           film_title,
           SUM(amount) AS revenue
    FROM v_payment_details
    WHERE category IS NOT NULL
    GROUP BY category, film_id, film_title
),
ranked AS (
    SELECT category,
           film_title,
           revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
    FROM film_revenue
)
SELECT category,
       film_title,
       revenue,
       category_rank
FROM ranked
WHERE category_rank = 1
ORDER BY category;
-- ---------------------------------------------------------
-- Q5: Query plans (EXPLAIN)
-- ---------------------------------------------------------
-- 5a) Filter on a single customer's payments
EXPLAIN FORMAT=TRADITIONAL
SELECT payment_id, amount, payment_date
FROM payment
WHERE customer_id = 526;

EXPLAIN FORMAT=TRADITIONAL
SELECT p.payment_id, p.amount, r.return_date
FROM payment AS p
JOIN rental AS r ON r.rental_id = p.rental_id
WHERE p.customer_id = 526;

EXPLAIN FORMAT=TRADITIONAL
SELECT payment_id, amount
FROM payment
WHERE amount > 10;
-- ---------------------------------------------------------
-- Q6: Total revenue per category (KPI)
-- Payments without a rental (no category) are excluded
-- ---------------------------------------------------------
SELECT category,
       COUNT(*)    AS payments_count,
       SUM(amount) AS revenue,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 2) AS revenue_pct
FROM v_payment_details
WHERE category IS NOT NULL
GROUP BY category
ORDER BY revenue DESC;

-- ---------------------------------------------------------
-- Q7: Customer spending concentration (KPI)
-- ---------------------------------------------------------
WITH customer_revenue AS (
    SELECT customer_id,
           SUM(amount) AS revenue
    FROM v_payment_details
    GROUP BY customer_id
),
ranked AS (
    SELECT customer_id,
           revenue,
           ROW_NUMBER() OVER (ORDER BY revenue DESC, customer_id) AS rn
    FROM customer_revenue
)
SELECT SUM(revenue)                                             AS total_revenue,
       SUM(CASE WHEN rn <= 10 THEN revenue ELSE 0 END)          AS top_10_revenue,
       ROUND(100 * SUM(CASE WHEN rn <= 10 THEN revenue ELSE 0 END)
             / SUM(revenue), 2)                                 AS top_10_pct,
       SUM(CASE WHEN rn <= 60 THEN revenue ELSE 0 END)          AS top_60_revenue,
       ROUND(100 * SUM(CASE WHEN rn <= 60 THEN revenue ELSE 0 END)
             / SUM(revenue), 2)                                 AS top_60_pct
FROM ranked;
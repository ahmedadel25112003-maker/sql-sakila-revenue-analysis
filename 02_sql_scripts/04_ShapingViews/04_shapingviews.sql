-- 04_shaping/views.sql
-- Goal: one clean analysis view. Grain = one payment.
-- LEFT JOINs keep the 5 payments that have no rental.

USE sakila;

CREATE OR REPLACE VIEW v_payment_details AS
SELECT p.payment_id,
       p.payment_date,
       DATE_FORMAT(p.payment_date, '%Y-%m-01') AS month_start,
       p.amount,
       c.customer_id,
       CONCAT_WS(' ', c.first_name, c.last_name) AS customer_name,
       p.rental_id,
       r.rental_date,
       r.return_date,
       CASE
           WHEN p.rental_id IS NULL    THEN 'no_rental'
           WHEN r.return_date IS NULL  THEN 'not_returned'
           ELSE 'returned'
       END AS rental_status,
       f.film_id,
       f.title AS film_title,
       cat.name AS category
FROM payment AS p
JOIN customer AS c            ON c.customer_id   = p.customer_id
LEFT JOIN rental AS r         ON r.rental_id     = p.rental_id
LEFT JOIN inventory AS i      ON i.inventory_id  = r.inventory_id
LEFT JOIN film AS f           ON f.film_id       = i.film_id
LEFT JOIN film_category AS fc ON fc.film_id      = f.film_id
LEFT JOIN category AS cat     ON cat.category_id = fc.category_id;

-- Check 1: grain preserved (no duplicated payments) and total unchanged
SELECT COUNT(*)                 AS rows_count,
       COUNT(DISTINCT payment_id) AS distinct_payments,
       SUM(amount)              AS total_revenue
FROM v_payment_details;

-- Check 2: revenue that has a category
SELECT SUM(amount) AS revenue_with_category
FROM v_payment_details
WHERE category IS NOT NULL;

-- Check 3: payments by rental status
SELECT rental_status,
       COUNT(*)    AS payments_count,
       SUM(amount) AS revenue
FROM v_payment_details
GROUP BY rental_status
ORDER BY rental_status;
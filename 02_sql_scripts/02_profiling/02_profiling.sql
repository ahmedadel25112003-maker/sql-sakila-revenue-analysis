-- 02_profiling.sql
-- Goal: profile the data we will analyze (period, nulls, duplicates, ranges)

USE sakila;

-- 1) Payment period and size
SELECT MIN(payment_date) AS first_payment,
       MAX(payment_date) AS last_payment,
       COUNT(*)          AS total_payments,
       SUM(amount)       AS total_revenue
FROM payment;

-- 2) Payments per month (to see which months are complete)
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month,
       COUNT(*)                           AS payments_count,
       SUM(amount)                        AS revenue
FROM payment
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY month;

-- 3) Range of payment amounts
SELECT MIN(amount)           AS min_amount,
       MAX(amount)           AS max_amount,
       ROUND(AVG(amount), 2) AS avg_amount,
       SUM(amount = 0)       AS zero_amount_payments
FROM payment;

-- 4) Rentals not returned yet
SELECT COUNT(*)                      AS total_rentals,
       COUNT(return_date)            AS returned,
       COUNT(*) - COUNT(return_date) AS not_returned
FROM rental;

-- 5) Customers with no payments
SELECT COUNT(*) AS customers_without_payments
FROM customer AS c
LEFT JOIN payment AS p ON p.customer_id = c.customer_id
WHERE p.payment_id IS NULL;

-- 6) Does every film have exactly one category?
SELECT COUNT(*)                   AS films_count,
       COUNT(DISTINCT fc.film_id) AS films_with_category
FROM film AS f
LEFT JOIN film_category AS fc ON fc.film_id = f.film_id;
-- 7) Payments that are not linked to any rental
SELECT COUNT(*)                       AS total_payments,
       COUNT(rental_id)               AS payments_with_rental,
       COUNT(*) - COUNT(rental_id)    AS payments_without_rental
FROM payment;

-- 8) Rentals that have more than one payment (expected: no rows)
SELECT rental_id, COUNT(*) AS payments_count
FROM payment
WHERE rental_id IS NOT NULL
GROUP BY rental_id
HAVING COUNT(*) > 1;
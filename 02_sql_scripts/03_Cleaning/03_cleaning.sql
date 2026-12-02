-- 03_cleaning.sql
-- Goal: document cleaning decisions. No data is modified in this project.

USE sakila;

-- Payments without a rental: how much revenue do they carry?
SELECT payment_id,
       customer_id,
       amount,
       payment_date
FROM payment
WHERE rental_id IS NULL
ORDER BY payment_date;

-- Their total, to reconcile category-level revenue against total revenue later
SELECT COUNT(*)    AS payments_without_rental,
       SUM(amount) AS amount_without_rental
FROM payment
WHERE rental_id IS NULL;
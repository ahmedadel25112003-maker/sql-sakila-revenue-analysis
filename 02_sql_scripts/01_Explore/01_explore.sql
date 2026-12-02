-- 01_explore.sql
-- Goal: understand the sakila tables, their sizes, and how they connect

USE sakila;

-- 1) Which tables and views exist?
SHOW TABLES;

-- 2) Structure of the tables we will use
DESCRIBE customer;
DESCRIBE payment;
DESCRIBE rental;
DESCRIBE inventory;
DESCRIBE film;
DESCRIBE film_category;
DESCRIBE category;

-- 3) How many rows in each table?
SELECT 'customer' AS table_name, COUNT(*) AS rows_count FROM customer
UNION ALL
SELECT 'payment', COUNT(*) FROM payment
UNION ALL
SELECT 'rental', COUNT(*) FROM rental
UNION ALL
SELECT 'inventory', COUNT(*) FROM inventory
UNION ALL
SELECT 'film', COUNT(*) FROM film
UNION ALL
SELECT 'film_category', COUNT(*) FROM film_category
UNION ALL
SELECT 'category', COUNT(*) FROM category;

-- 4) How are the tables connected? (foreign keys)
SELECT TABLE_NAME, COLUMN_NAME, CONSTRAINT_NAME,
       REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'sakila'
  AND REFERENCED_TABLE_NAME IS NOT NULL
  AND TABLE_NAME IN ('payment', 'rental', 'inventory', 'film_category')
ORDER BY TABLE_NAME, COLUMN_NAME;

-- Payments that are not linked to any rental
SELECT COUNT(*) AS total_payments,
       COUNT(rental_id) AS payments_with_rental,
       COUNT(*) - COUNT(rental_id) AS payments_without_rental
FROM payment;

-- Rentals that have more than one payment
SELECT rental_id, COUNT(*) AS payments_count
FROM payment
WHERE rental_id IS NOT NULL
GROUP BY rental_id
HAVING COUNT(*) > 1;
--## Part A — Keys & Relationships

--Q1. List every table in Northwind that has a composite primary key. (Hint: pg_constraint, conkey)

SELECT conrelid::regclass AS table_name, conname, conkey,contype
FROM pg_constraint
where array_length(conkey, 1) > 1 AND contype = 'p' 
AND connamespace = 2200;
-- Row count: 3

--Q2Which tables hold a foreign key that references products?

SELECT conrelid::regclass AS table_name,
       conname,
       conkey,
       contype
FROM pg_constraint
WHERE contype = 'f'
AND connamespace = 2200
AND confrelid = 'products'::regclass;

-- Row count: 1

--Q3.In your own words (as a SQL comment), name the relationship type between:

-- customers → orders
-- orders ↔ products
-- employees → employees

customers → orders	One-to-many
orders ↔ products	Many-to-many through order_details
employees → employees	Self-referencing one-to-many


--## Part B — Filtering, Sorting, NULLs

--Q4. List the distinct cities in Germany where customers are located, alphabetically.


SELECT DISTINCT city
FROM customers
WHERE country = 'Germany'
ORDER BY city;

-- Row count: 11

--Q5.Show the top 5 most expensive products that are not discontinued.
--SELECT * FROM products

SELECT product_name, unit_price
FROM products
WHERE discontinued = 0
ORDER BY unit_price DESC
LIMIT 5;

-- Row count: 5

--Q6Find products priced between 15 and 25 whose name contains "ch" in any case.

SELECT product_name, unit_price
FROM products
WHERE product_name ILIKE '%ch%'
AND unit_price BETWEEN 15 AND 25;

-- Row count: 6

--Q7 List customers with no fax number, showing the text No Fax instead of NULL.


SELECT customer_id,
       COALESCE(fax, 'No Fax') AS fax
FROM customers
WHERE fax IS NULL;

-- Row count: 22

--## Part C — CASE, Strings, Dates

--Q8. Classify every product as Out of stock (stock = 0), Reorder (stock ≤ reorder level) or OK.


--SELECT product_id, product_name,units_in_stock,units_on_order 
--FROM products

SELECT product_id,
       product_name,
       units_in_stock,
       reorder_level,
       CASE
           WHEN units_in_stock = 0 THEN 'Out of stock'
           WHEN units_in_stock <= reorder_level THEN 'Reorder'
           ELSE 'OK'
       END AS stock_status
FROM products;

-- Row count: 77
--Q9.Show each employee as First LASTNAME and their 
--years of service as of 1998‑12‑31, longest first.

--SELECT * FROM employees

SELECT first_name || ' ' || UPPER(last_name) AS employee_name,
       EXTRACT(YEAR FROM AGE(DATE '1998-12-31', hire_date)) AS years_of_service
FROM employees
ORDER BY years_of_service DESC;

-- Row count: 9

--Q10. Show the number of orders per month in 1997 using a label like Jan 1997, 
--in calendar order.

--SELECT * FROM orders

SELECT TO_CHAR(order_date, 'Mon YYYY') AS order_month,
       COUNT(*) AS total_orders
FROM orders
WHERE EXTRACT(YEAR FROM order_date) = 1997
GROUP BY TO_CHAR(order_date, 'Mon YYYY'),
         EXTRACT(MONTH FROM order_date)
ORDER BY EXTRACT(MONTH FROM order_date);
-- Row count: 12


--Q11. Average days to ship per shipper (ship_via) for shipped orders only, rounded to 1 decimal.
SELECT ship_via,
       ROUND(AVG(shipped_date - order_date), 1) AS avg_days_to_ship
FROM orders
WHERE shipped_date IS NOT NULL
GROUP BY ship_via
ORDER BY ship_via;

-- Row count: 3

--## Part D — Aggregates, GROUP BY, HAVING

--Q12. Countries with more than 5 customers.

SELECT country, COUNT(*) AS total_customers
FROM customers
GROUP BY country
HAVING COUNT(*) > 5;

-- Row count: 5


--Q13. Total freight per ship country in 1998, only where total freight > 1000, 
--highest first.


SELECT ship_country, SUM(freight) AS total_freight
FROM orders
WHERE EXTRACT(YEAR FROM order_date) = 1998
GROUP BY ship_country
HAVING SUM(freight) > 1000
ORDER BY total_freight DESC;

-- Row count: 8

--Q14. All orders shipped late with the number of days late, worst first.

SELECT order_id,
       order_date,
       required_date,
       shipped_date,
       shipped_date - required_date AS days_late
FROM orders
WHERE shipped_date > required_date
ORDER BY days_late DESC;
-- Row count: 37
--Q15. Product count and average price per category,
--only categories whose average price > 25.

SELECT category_id,
       COUNT(*) AS product_count,
       AVG(unit_price) AS average_price
FROM products
GROUP BY category_id
HAVING AVG(unit_price) > 25;

-- Row count: 5

--## Part E — Execution Order (think, then fix)

--Q16. Why does this query fail? Explain, then fix it.
SELECT ship_country, COUNT(*) AS n
FROM orders
WHERE n > 20
GROUP BY ship_country;

--This query fails because where executes before SELECT so count(*)is not yet created. also
--where cannot directly filter aggregate results.with aggretion we must use having to filter the result

-- correct query

SELECT ship_country, COUNT(*) AS n
FROM orders
GROUP BY ship_country
HAVING count(*) >20

-- Row count: 13

-- Q17Using PostgreSQL's DISTINCT ON, show the most expensive product in each category.
SELECT DISTINCT ON (category_id)
       category_id,
       product_name,
       unit_price
FROM products
ORDER BY category_id, unit_price DESC;

-- Row count: 8




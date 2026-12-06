--Advanced SQL on Northwind
--Due: 2026-12-07

--Use the northwind database in the SQL Lab. Prefix anything you create with your initials.

--# Day 3 Assignment — Advanced SQL Programming

--**Database:** `northwind` · **Server:** PostgreSQL 17 (`psql`)
--**Time:** 2 hours · **Submit:** `day3_<yourname>.sql` with `-- Qn` above each answer
--Create all objects in a schema called `training` (`CREATE SCHEMA IF NOT EXISTS training;`).

## Part A — CTEs

--Q1. Using a CTE, list customers whose **total revenue is above the average customer revenue**.

WITH revenue AS(SELECT c.customer_id, 
  c.company_name,
 COALESCE(SUM(unit_price * quantity * (1 - discount)),0) AS total_revenue
from customers c
LEFT JOIN  orders o
 ON c.customer_id = o.customer_id
LEFT JOIN order_details od
ON o.order_id = od.order_id
GROUP BY c.customer_id,  c.company_name)

SELECT customer_id,company_name,total_revenue
FROM revenue
WHERE total_revenue>(
select avg(total_revenue) 
From revenue )

---Row Count:30




















--2. Using a **recursive CTE**, list everyone who reports to **Andrew Fuller (employee_id 2)** directly or indirectly, with their level (1 = direct).

--## Part B — Window Functions & Ranking
WITH RECURSIVE hierarchy AS (
    SELECT employee_id,
           CONCAT(first_name, ' ', last_name) AS employee_name,
           reports_to,
           1 AS level
    FROM employees
    WHERE reports_to = 2


UNION ALL
SELECT e.employee_id,
           CONCAT(e.first_name, ' ', e.last_name),
           e.reports_to,
           h.level + 1
    FROM employees e
    INNER JOIN hierarchy h
        ON e.reports_to = h.employee_id
)
SELECT *
FROM hierarchy
ORDER BY level;


--Row Count:8

3. For every product show its price, the **category average**, and the **% difference** from that average.

WITH product_average AS 
(SELECT product_name, unit_price,
Avg(unit_price) over (PArtition by category_id) as average_price
 
From products)
SELECT product_name, unit_price,average_price, 
((average_price- unit_price)/average_price)*100 as percent_difference
FROM product_average

--Row Count:77






--Q4. Show **1997 revenue by month** with a **running total**.


WITH monthly_revenue AS (
	SELECT EXTRACT(MONTH FROM o.order_date) AS month,
           SUM(od.unit_price * od.quantity *
		   (1 - od.discount)) AS revenue
    FROM orders o
    INNER JOIN order_details od
        ON o.order_id = od.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 1997
    GROUP BY EXTRACT(Month FROM o.order_date)
	)
	
SELECT month 
       revenue,
       SUM(revenue) OVER (
           ORDER BY month
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM monthly_revenue
ORDER BY month;



--Row output: 12



--Q5. Rank employees by **number of orders** using both `RANK()` and `DENSE_RANK()`.

SELECT e.employee_id,
       CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       COUNT(o.order_id) AS total_orders,
       RANK() OVER (ORDER BY COUNT(o.order_id) DESC) AS order_rank,
       DENSE_RANK() OVER (ORDER BY COUNT(o.order_id) DESC) AS dense_order_rank
FROM employees e
LEFT JOIN orders o
    ON e.employee_id = o.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY total_orders DESC;

---Row Count:9


--Q6. Show the **top 3 best-selling products (by quantity) in each category**.
WITH quantityRange AS (SELECT c.category_name,
       p.product_name,
       SUM(od.quantity) AS total_quantity,
	   DENSE_RANK() OVER (PARTITION BY c.category_id
	   ORDER BY SUM(od.quantity) DESC ) as rnk
	   
FROM products p
INNER JOIN order_details od
    ON p.product_id = od.product_id
INNER JOIN categories c
    ON p.category_id = c.category_id
GROUP BY c.category_name, p.product_id, p.product_name,c.category_id)
SELECT category_name,product_name,rnk
FROM quantityRange 
WHERE rnk<4;

--Row Count = 24


--## Part C — LEAD / LAG

--Q7. For each customer, compute the **days since their previous order**; 
--show only gaps **greater than 90 days**, largest first.
WITH order_history AS(SELECT customer_id,
       order_id,
       order_date,
       LAG(order_date) OVER (
           PARTITION BY customer_id
           ORDER BY order_date
       ) AS previous_order_date
FROM orders

)
SELECT customer_id,
       order_id,
       order_date,
       previous_order_date,
       order_date-previous_order_date AS days_gap
FROM order_history
WHERE order_date-previous_order_date>90
ORDER BY days_gap DESC;

--Row Count:152


--8. Show **revenue per quarter** and the **change vs the previous quarter**.
-- Q8. Revenue per quarter and change vs previous quarter

-- Q8
WITH quarterly_revenue AS (
    SELECT EXTRACT(YEAR FROM o.order_date) AS year,
           EXTRACT(QUARTER FROM o.order_date) AS quarter,
           SUM(od.unit_price * od.quantity *
               (1 - od.discount)) AS revenue
    FROM orders o
    INNER JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY EXTRACT(YEAR FROM o.order_date),
             EXTRACT(QUARTER FROM o.order_date)
)
SELECT year,
       quarter,
       ROUND(revenue::NUMERIC, 2) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (
           ORDER BY year, quarter
       ))::NUMERIC, 2) AS revenue_change
FROM quarterly_revenue
ORDER BY year, quarter;



--Row Count: 8


--## Part D — PIVOT / UNPIVOT

--Q9. Pivot: number of orders for `USA, Germany, Brazil, France, UK` (rows) 
--by **year 1996 / 1997 / 1998** (columns).
SELECT ship_country,
       COUNT(*) FILTER (
           WHERE EXTRACT(YEAR FROM order_date) = 1996
       ) AS "1996",
       COUNT(*) FILTER (
           WHERE EXTRACT(YEAR FROM order_date) = 1997
       ) AS "1997",
       COUNT(*) FILTER (
           WHERE EXTRACT(YEAR FROM order_date) = 1998
       ) AS "1998"
FROM orders
WHERE ship_country IN ('USA', 'Germany', 'Brazil', 'France', 'UK')
GROUP BY ship_country
ORDER BY ship_country;

--Q10. Unpivot: turn each employee's `home_phone`, `extension` and `city` columns into rows of 
--`(employee_id, attribute, value)`.
SELECT e.employee_id,
       u.attribute,
       u.value
FROM employees e
CROSS JOIN LATERAL (
    VALUES
        ('home_phone', e.home_phone),
        ('extension', e.extension),
        ('city', e.city)
) AS u(attribute, value)
ORDER BY e.employee_id, u.attribute;

--Row Count:27

--## Part E — Views, Materialized Views, Temp Tables

--Q11. Create view `training.v_product_sales` (product, category, units sold, revenue). 
--Query the top 10 by revenue.


CREATE OR REPLACE VIEW training.v_product_sales AS
SELECT p.product_name,
       c.category_name,
       SUM(od.quantity) AS units_sold,
       SUM(od.unit_price * od.quantity *
           (1 - od.discount)) AS revenue
FROM products p
INNER JOIN categories c
    ON p.category_id = c.category_id
INNER JOIN order_details od
    ON p.product_id = od.product_id
GROUP BY p.product_id,
         p.product_name,
         c.category_name;

SELECT *
FROM training.v_product_sales
ORDER BY revenue DESC
LIMIT 10;

--Row count: 10




--Q12. Create materialized view `training.mv_country_year` (ship country, year, revenue). 
--Add the index required to run `REFRESH MATERIALIZED VIEW CONCURRENTLY` and run it.

CREATE MATERIALIZED VIEW training.mv_country_year AS
SELECT o.ship_country,
       EXTRACT(YEAR FROM o.order_date) AS year,
       SUM(od.unit_price * od.quantity *
           (1 - od.discount)) AS revenue
FROM orders o
INNER JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY o.ship_country,
         EXTRACT(YEAR FROM o.order_date);

CREATE UNIQUE INDEX idx_mv_country_year
ON training.mv_country_year (ship_country, year);

REFRESH MATERIALIZED VIEW CONCURRENTLY
training.mv_country_year;

SELECT *
FROM training.mv_country_year
ORDER BY ship_country, year;

SELECT COUNT(*)
FROM training.mv_country_year;

--DROP MATERIALIZED VIEW IF EXISTS training.mv_country_year;

SELECT ship_country,
       year,
       ROUND(revenue::NUMERIC, 2) AS revenue
FROM training.mv_country_year
where ship_country = 'Germany'
ORDER BY ship_country, year;

--Row Count:3 for Germany


--Q13. Create a **temp table** of discontinued products with their **last order date**. Prove (in a 2nd psql session) that it is not visible elsewhere.

## Part F — Functions & Procedures

CREATE TEMP TABLE temp_discontinued_products AS
SELECT p.product_id,
       p.product_name,
       MAX(o.order_date) AS last_order_date
FROM products p
LEFT JOIN order_details od
    ON p.product_id = od.product_id
LEFT JOIN orders o
    ON od.order_id = o.order_id
WHERE p.discontinued = 1
GROUP BY p.product_id, p.product_name;

-- Session 1
SELECT *
FROM temp_discontinued_products
ORDER BY last_order_date DESC NULLS LAST;

SELECT pg_backend_pid();

--14. Write function `training.fn_employee_sales(p_emp INT, p_year INT) RETURNS NUMERIC`. 
--Use it to list 1997 sales for every employee.

CREATE OR REPLACE FUNCTION training.fn_employee_sales(
    p_emp INT,
    p_year INT
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    total_sales NUMERIC;
BEGIN
    SELECT COALESCE(
        SUM(od.unit_price * od.quantity *
            (1 - od.discount))::NUMERIC, 0
    )
    INTO total_sales
    FROM orders o
    INNER JOIN order_details od
        ON o.order_id = od.order_id
    WHERE o.employee_id = p_emp
      AND EXTRACT(YEAR FROM o.order_date) = p_year;

    RETURN total_sales;
END;
$$;
-- List 1997 sales for every employee.

SELECT employee_id,
       CONCAT(first_name, ' ', last_name) AS employee_name,
       ROUND(
           training.fn_employee_sales(employee_id, 1997),
           2
       ) AS total_sales
FROM employees
ORDER BY total_sales DESC;

--Row Count:9

--Q15. Write procedure `training.sp_restock(p_product INT, p_qty INT)` that:
   -- - raises an error if `p_qty <= 0`
    -- raises an error if the product doesn't exist
    -- adds stock and writes a row to `training.stock_audit`
    --Test it inside `BEGIN … ROLLBACK`.

CREATE TABLE IF NOT EXISTS training.stock_audit (
    audit_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INT NOT NULL,
    quantity_added INT NOT NULL,
    old_stock INT,
    new_stock INT,
    audit_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE PROCEDURE training.sp_restock(
    p_product INT,
    p_qty INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_old_stock INT;
    v_new_stock INT;
BEGIN
    -- Validate quantity.
    IF p_qty IS NULL OR p_qty <= 0 THEN
        RAISE EXCEPTION
            'Quantity must be greater than zero';
    END IF;

    -- Check whether the product exists.
    SELECT units_in_stock
    INTO v_old_stock
    FROM products
    WHERE product_id = p_product
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Product % does not exist', p_product;
    END IF;

    -- Update stock.
    UPDATE products
    SET units_in_stock = COALESCE(units_in_stock, 0) + p_qty
    WHERE product_id = p_product
    RETURNING units_in_stock INTO v_new_stock;

    -- Insert stock audit record.
    INSERT INTO training.stock_audit (
        product_id,
        quantity_added,
        old_stock,
        new_stock
    )
    VALUES (
        p_product,
        p_qty,
        v_old_stock,
        v_new_stock
    );
END;
$$;

-- Test the procedure.

BEGIN;

SELECT product_id, product_name, units_in_stock
FROM products
WHERE product_id = 1;

CALL training.sp_restock(1, 20);

SELECT product_id, product_name, units_in_stock
FROM products
WHERE product_id = 1;

SELECT *
FROM training.stock_audit
ORDER BY audit_id DESC;

ROLLBACK;

## Part G — Duplicates

--Q16. Create `training.od_copy` from `order_details` (orders < 10260), 
--then insert orders < 10255 again to create duplicates. **Find** the duplicate keys, 
---**delete** the extras keeping one, and confirm the final count.

-- Q16

-- Step 1: Create a copy of order_details.
CREATE TABLE training.od_copy AS
SELECT *
FROM order_details
WHERE order_id < 10260;

-- Step 2: Insert duplicate records.
INSERT INTO training.od_copy
SELECT *
FROM order_details
WHERE order_id < 10255;

-- Step 3: Find duplicate keys.
SELECT order_id,
       product_id,
       COUNT(*) AS duplicate_count
FROM training.od_copy
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- Expected: 20 rows


-- Step 4: Delete duplicates, keeping one record.
WITH duplicates AS (
    SELECT ctid,
           ROW_NUMBER() OVER (
               PARTITION BY order_id, product_id
               ORDER BY ctid
           ) AS rn
    FROM training.od_copy
)
DELETE FROM training.od_copy
WHERE ctid IN (
    SELECT ctid
    FROM duplicates
    WHERE rn > 1
);

-- Expected: DELETE 20


-- Step 5: Verify no duplicates remain.
SELECT order_id,
       product_id,
       COUNT(*) AS duplicate_count
FROM training.od_copy
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- Expected: 0 rows


-- Step 6: Confirm final count.
SELECT *
FROM training.od_copy;

-- RowCount : 34


















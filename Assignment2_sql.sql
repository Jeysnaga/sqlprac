-- Day 2 Assignment — Joins & Advanced SQL

--**Database:** `northwind` · **Server:** PostgreSQL 17 (`psql`)
--**Time:** 90 minutes · **Submit:** `day2_<yourname>.sql` with `-- Qn` above each query

--## Part A — Inner & Multi-table Joins

--Q1. For orders placed in **December 1997**, show order id, order date, 
--customer company name and the **employee's full name**.
--SELECT * From orders;
--SELECT * From Employees;
--SELECT * From Customers

SELECT o.order_id,
o.order_date,
c.company_name, 
CONCAT(e.first_name, ' ', e.last_name) 
FROM orders o
INNER JOIN customers c 
on o.customer_id = c.Customer_id
INNER JOIN employees e
on o.employee_id = e.employee_id
WHERE
EXTRACT(YEAR FROM o.order_date)= 1997 AND
EXTRACT(MONTH FROM o.order_date)=12

--Row Output = 48


--Q2. List every product with its **category name** and **supplier company name**, 
--sorted by category then product.
--SELECT * from products


SELECT p.product_name,
c.category_name,
s.company_name AS supplier_name
FROM products p
INNER JOIN categories c
ON p.category_id = c.category_id
INNER JOIN suppliers s
ON p.supplier_id = s.supplier_id
ORDER BY c.category_name, p.product_name;



--Row Output 77



--Q3. Show **total revenue per shipper** (`shippers.company_name`), 
--using `unit_price * quantity * (1 - discount)`, highest first.

--SELECT *  FROM shippers
--SELECT * FROM orders
--SELECT * FROM order_details

SELECT s.company_name AS shipper_name, 
SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue
FROM orders o
INNER JOIN shippers s
ON o.ship_via = s.shipper_id
INNER JOIN order_details od
ON o.order_id = od.order_id
GROUP BY s.company_name 
ORDER BY total_revenue DESC;

--Row Count: 3




--## Part B — Outer Joins

--Q4. List customers who have **never placed an order** (use a LEFT JOIN).

SELECT c.customer_id,
c.company_name
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Row count:2

--Q5. Show **every customer** with their number of orders in **1998** — 
--customers with zero orders must still appear.
--*Hint: think carefully about whether the date filter belongs in `ON` or `WHERE`.*

SELECT c.customer_id,
c.company_name,
COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
AND EXTRACT(YEAR FROM o.order_date) = 1998
GROUP BY c.customer_id, c.company_name
ORDER BY total_orders DESC;

-- Row Count:91

## Part C — Self & Cross Joins

--Q6. Show each employee's name, their **manager's name** and the manager's title. 
--The top boss must appear with a NULL manager.



--SELECT * FROM employees;


SELECT CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
       m.title AS manager_title
FROM employees e
LEFT JOIN employees m
    ON e.reports_to = m.employee_id;

-- Row Count:9


--Q7. Count the number of **direct reports per manager**.

SELECT m.employee_id AS manager_id,
CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
COUNT(e.employee_id) AS direct_reports
FROM employees m
INNER JOIN employees e
ON m.employee_id = e.reports_to
GROUP BY m.employee_id, m.first_name, m.last_name
ORDER BY direct_reports DESC;

--Row Count:2



--Q8. List **pairs of products from the same supplier** — 
--each pair once, never a product paired with itself.

--SELECT * FROM products
--SELECT * FROM suppliers

SELECT p1.supplier_id,
p1.product_name AS product_1,
p2.product_name AS product_2
FROM products p1
INNER JOIN products p2
ON p1.supplier_id = p2.supplier_id
AND p1.product_id < p2.product_id
ORDER BY p1.supplier_id, p1.product_id, p2.product_id;

-- Row Count:80



--Q9. Build a grid of **every category × every year (1996, 1997, 1998)** 4
--with revenue, showing `0` where there were no sales.
 --*Hint: `CROSS JOIN generate_series(1996,1998)`.*

WITH revenue_data AS (
	SELECT p.category_id,
           EXTRACT(YEAR FROM o.order_date) AS order_year,
           SUM(od.unit_price * od.quantity *
               (1 - od.discount)) AS total_revenue
    FROM products p
    INNER JOIN order_details od
        ON p.product_id = od.product_id
    INNER JOIN orders o
        ON od.order_id = o.order_id
    GROUP BY p.category_id,
             EXTRACT(YEAR FROM o.order_date)
)

SELECT c.category_name,
       y.sales_year,
       COALESCE(r.total_revenue, 0) AS revenue
FROM categories c
CROSS JOIN generate_series(1996, 1998) AS y(sales_year)
LEFT JOIN revenue_data r
    ON c.category_id = r.category_id
    AND y.sales_year = r.order_year
ORDER BY c.category_name, y.sales_year;



--Row Count:24


## Part D — Set Operators

--Q10. Produce **one distinct list of (city, country)** 
--where Northwind has customers **or** suppliers.

SELECT city, country
FROM customers
UNION
SELECT city, country
FROM suppliers
ORDER BY country, city;

-- Row Count:93









--Q11. Which **cities have both** a customer and a supplier?

SELECT city, country
FROM customers
INTERSECT
SELECT city, country
FROM suppliers
ORDER BY city;



--Row Count:5

--## Part E — Subqueries

--Q12. Products priced **above the overall average** price.

SELECT product_id, product_name, unit_price
FROM products
WHERE unit_price > (
    SELECT AVG(unit_price)
    FROM products
);

--Row Count:25


--Q13. Products priced **above the average of their own category** (correlated subquery).

SELECT product_id, product_name, unit_price
FROM products p
WHERE p.unit_price > (
    SELECT AVG(unit_price)
    FROM products p1
	where p.category_id = p1.category_id
);


--Row Count:27


--Q14. Customers who have ordered **'Chai'** — use `EXISTS`.

SELECT c.customer_id,
       c.company_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    INNER JOIN order_details od
        ON o.order_id = od.order_id
    INNER JOIN products p
        ON od.product_id = p.product_id
    WHERE o.customer_id = c.customer_id
    AND p.product_name = 'Chai'
);

-- Row count:31

--Q15. Customers who have **never ordered any 'Beverages'** product — use `NOT EXISTS`.

SELECT c.customer_id,
       c.company_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    INNER JOIN order_details od
        ON o.order_id = od.order_id
    INNER JOIN products p
        ON od.product_id = p.product_id
    INNER JOIN categories cat
        ON p.category_id = cat.category_id
    WHERE o.customer_id = c.customer_id
    AND cat.category_name = 'Beverages'
);

-- Row count:8

--Q16. Orders whose **total value is greater than the average order value**.


SELECT order_id,
       SUM(unit_price * quantity * (1 - discount)) AS order_value
FROM order_details
GROUP BY order_id
HAVING SUM(unit_price * quantity * (1 - discount)) > (
    SELECT AVG(order_value)
    FROM (
        SELECT SUM(unit_price * quantity * (1 - discount)) AS order_value
        FROM order_details
        GROUP BY order_id
    ) AS order_totals
);

--Row Count:282
--Q17. Each employee's **single largest order** by value.

SELECT CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
       MAX(ot.order_value) AS largest_order_value
FROM employees e
INNER JOIN (
    SELECT o.employee_id,
           o.order_id,
           SUM(od.unit_price * od.quantity *
               (1 - od.discount)) AS order_value
    FROM orders o
    INNER JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY o.employee_id, o.order_id
) AS ot
    ON e.employee_id = ot.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name;
--## Part F — Concept Check

-- Row count:9

--18. Explain (in a comment) 
--why `WHERE customer_id NOT IN (SELECT customer_id FROM t)` 
--can return **zero rows** even when matching customers exist, 
--and give two safe alternatives.


-- ANS:NOT IN returns zero rows if the subquery contains NULL because comparisons become UNKNOWN for non-matching values; use NOT EXISTS or exclude NULL values using IS NOT NULL.




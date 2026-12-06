-- =====================================================
-- PROJECT: FRAUD DETECTION AND TRANSACTION ANALYSIS
-- DATABASE: PostgreSQL
-- =====================================================
--Q11) Design and CREATE two related tables — transactions and merchants — with 
--appropriate data types, PRIMARY KEY constraints, and a FOREIGN KEY linking them; 
--document your schema choices.
CREATE SCHEMA IF NOT EXISTS fraud_analysis;

-- Drop child table first because of foreign key.

DROP TABLE IF EXISTS fraud_analysis.transactions;
DROP TABLE IF EXISTS fraud_analysis.merchants;

-- Create parent table.

CREATE TABLE fraud_analysis.merchants (
    merchant_id INT PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    country VARCHAR(50) DEFAULT 'United Kingdom',
    registered_date DATE NOT NULL
);

-- Create child table.

CREATE TABLE fraud_analysis.transactions (
    transaction_id INT PRIMARY KEY,
    merchant_id INT NOT NULL,
    transaction_date TIMESTAMP NOT NULL,
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN (
            'Completed', 'Pending', 'Cancelled', 'Declined'
        )),
    is_fraud BOOLEAN NOT NULL DEFAULT FALSE,
    currency CHAR(3) NOT NULL DEFAULT 'GBP',

    CONSTRAINT fk_merchant
        FOREIGN KEY (merchant_id)
        REFERENCES fraud_analysis.merchants(merchant_id)
        ON DELETE RESTRICT
);

--Q2) INSERT at least 15 realistic rows into each table, then use UPDATE to 
--correct a merchant's city and DELETE to remove a cancelled transaction — verify 
--each change with a SELECT.

-- Insert 15 merchants.

INSERT INTO fraud_analysis.merchants
(merchant_id, merchant_name, category, city,
 country, registered_date)
VALUES
(1, 'Fresh Market', 'Grocery', 'London',
 'United Kingdom', '2023-01-15'),

(2, 'Tech World', 'Electronics', 'Manchester',
 'United Kingdom', '2023-02-10'),

(3, 'Style Hub', 'Fashion', 'London',
 'United Kingdom', '2023-03-12'),

(4, 'Skyline Travel', 'Travel', 'Birmingham',
 'United Kingdom', '2023-04-20'),

(5, 'Quick Eats', 'Food', 'Leeds',
 'United Kingdom', '2023-05-15'),

(6, 'Digital Store', 'Electronics', 'Liverpool',
 'United Kingdom', '2023-06-18'),

(7, 'Urban Fashion', 'Fashion', 'Bristol',
 'United Kingdom', '2023-07-21'),

(8, 'Global Flights', 'Travel', 'London',
 'United Kingdom', '2023-08-11'),

(9, 'Daily Needs', 'Grocery', 'Oxford',
 'United Kingdom', '2023-09-05'),

(10, 'Food Express', 'Food', 'Cambridge',
 'United Kingdom', '2023-10-14'),

(11, 'Smart Gadgets', 'Electronics', 'Reading',
 'United Kingdom', '2023-11-22'),

(12, 'Luxury Boutique', 'Fashion', 'London',
 'United Kingdom', '2024-01-10'),

(13, 'Holiday Plus', 'Travel', 'Brighton',
 'United Kingdom', '2024-02-12'),

(14, 'Green Basket', 'Grocery', 'York',
 'United Kingdom', '2024-03-15'),

(15, 'City Cafe', 'Food', 'London',
 'United Kingdom', '2024-04-20');

SELECT *
FROM fraud_analysis.merchants
ORDER BY merchant_id;

-- row count: 15



INSERT INTO fraud_analysis.transactions
(transaction_id, merchant_id, transaction_date,
 amount, payment_method, status, is_fraud)
VALUES
-- January transactions
(1001, 1, '2026-01-03 09:15:00', 45.50,
 'Debit Card', 'Completed', FALSE),
(1002, 2, '2026-01-05 10:30:00', 850.00,
 'Credit Card', 'Completed', TRUE),
(1003, 3, '2026-01-06 11:20:00', 120.00,
 'Credit Card', 'Completed', FALSE),
(1004, 4, '2026-01-08 12:10:00', 1250.00,
 'Credit Card', 'Completed', TRUE),
(1005, 5, '2026-01-10 13:00:00', 25.00,
 'Debit Card', 'Completed', FALSE),
(1006, 6, '2026-01-12 14:30:00', 950.00,
 'Credit Card', 'Completed', TRUE),
(1007, 7, '2026-01-14 15:00:00', 180.00,
 'Debit Card', 'Completed', FALSE),
(1008, 8, '2026-01-16 16:10:00', 1500.00,
 'Credit Card', 'Completed', TRUE),
(1009, 9, '2026-01-18 17:20:00', 65.00,
 'Debit Card', 'Completed', FALSE),
(1010, 10, '2026-01-20 18:00:00', 35.00,
 'Debit Card', 'Completed', FALSE),
(1011, 11, '2026-01-22 09:30:00', 700.00,
 'Credit Card', 'Completed', TRUE),
(1012, 12, '2026-01-24 10:00:00', 550.00,
 'Credit Card', 'Completed', TRUE),
(1013, 13, '2026-01-26 11:00:00', 1100.00,
 'Bank Transfer', 'Completed', FALSE),
(1014, 14, '2026-01-28 12:00:00', 75.00,
 'Debit Card', 'Completed', FALSE),
(1015, 15, '2026-01-30 13:00:00', 18.50,
 'Debit Card', 'Completed', FALSE),

-- February transactions
(1016, 1, '2026-02-02 09:00:00', 55.00,
 'Debit Card', 'Completed', FALSE),
(1017, 2, '2026-02-04 10:00:00', 1200.00,
 'Credit Card', 'Completed', TRUE),
(1018, 3, '2026-02-06 11:00:00', 200.00,
 'Credit Card', 'Completed', TRUE),
(1019, 4, '2026-02-08 12:00:00', 900.00,
 'Credit Card', 'Completed', FALSE),
(1020, 5, '2026-02-10 13:00:00', 32.00,
 'Debit Card', 'Completed', FALSE),
(1021, 6, '2026-02-12 14:00:00', 1500.00,
 'Credit Card', 'Completed', TRUE),
(1022, 7, '2026-02-14 15:00:00', 220.00,
 'Credit Card', 'Completed', TRUE),
(1023, 8, '2026-02-16 16:00:00', 1800.00,
 'Credit Card', 'Completed', TRUE),
(1024, 9, '2026-02-18 17:00:00', 85.00,
 'Debit Card', 'Completed', FALSE),
(1025, 10, '2026-02-20 18:00:00', 42.00,
 'Debit Card', 'Completed', FALSE),
(1026, 11, '2026-02-22 09:00:00', 950.00,
 'Credit Card', 'Completed', FALSE),
(1027, 12, '2026-02-24 10:00:00', 800.00,
 'Credit Card', 'Completed', TRUE),
(1028, 13, '2026-02-25 11:00:00', 1400.00,
 'Bank Transfer', 'Completed', TRUE),
(1029, 14, '2026-02-26 12:00:00', 90.00,
 'Debit Card', 'Completed', FALSE),
(1030, 15, '2026-02-28 13:00:00', 22.00,
 'Debit Card', 'Completed', FALSE),

-- March transactions
(1031, 1, '2026-03-02 09:00:00', 70.00,
 'Debit Card', 'Completed', FALSE),
(1032, 2, '2026-03-04 10:00:00', 1600.00,
 'Credit Card', 'Completed', TRUE),
(1033, 3, '2026-03-06 11:00:00', 150.00,
 'Debit Card', 'Completed', FALSE),
(1034, 4, '2026-03-08 12:00:00', 2000.00,
 'Credit Card', 'Completed', TRUE),
(1035, 5, '2026-03-10 13:00:00', 40.00,
 'Debit Card', 'Completed', FALSE),
(1036, 6, '2026-03-12 14:00:00', 1800.00,
 'Credit Card', 'Completed', TRUE),
(1037, 7, '2026-03-14 15:00:00', 300.00,
 'Credit Card', 'Completed', TRUE),
(1038, 8, '2026-03-16 16:00:00', 2500.00,
 'Credit Card', 'Completed', TRUE),
(1039, 9, '2026-03-18 17:00:00', 100.00,
 'Debit Card', 'Completed', FALSE),
(1040, 10, '2026-03-20 18:00:00', 50.00,
 'Debit Card', 'Completed', TRUE),
(1041, 11, '2026-03-22 09:00:00', 1100.00,
 'Credit Card', 'Completed', TRUE),
(1042, 12, '2026-03-24 10:00:00', 1000.00,
 'Credit Card', 'Completed', TRUE),
(1043, 13, '2026-03-26 11:00:00', 1700.00,
 'Bank Transfer', 'Completed', TRUE),
(1044, 14, '2026-03-28 12:00:00', 95.00,
 'Debit Card', 'Completed', FALSE),
(1045, 15, '2026-03-30 13:00:00', 28.00,
 'Debit Card', 'Cancelled', FALSE);

SELECT *
FROM fraud_analysis.transactions
ORDER BY transaction_id;

-- row count: 45


-- Check merchant city before update.

SELECT merchant_id, merchant_name, city
FROM fraud_analysis.merchants
WHERE merchant_id = 2;

-- Correct merchant city.

UPDATE fraud_analysis.merchants
SET city = 'London'
WHERE merchant_id = 2;

-- Verify update.

SELECT merchant_id, merchant_name, city
FROM fraud_analysis.merchants
WHERE merchant_id = 2;

-- Expected city: London


-- Check cancelled transaction before deletion.

SELECT *
FROM fraud_analysis.transactions
WHERE transaction_id = 1045;

-- Delete cancelled transaction.

DELETE FROM fraud_analysis.transactions
WHERE transaction_id = 1045
  AND status = 'Cancelled';

-- Verify deletion.

SELECT *
FROM fraud_analysis.transactions
WHERE transaction_id = 1045;

-- Expected row count: 0

SELECT COUNT(*) AS total_transactions
FROM fraud_analysis.transactions;

-- Expected count: 44

--3) Write three analytical queries: a fraud rate by merchant category report, 
--a monthly transaction volume trend, and a top-10 high-risk merchants query using subqueries or CTEs.

--Report 1 — Fraud rate by merchant category

WITH category_summary AS (
    SELECT m.category,
           COUNT(*) AS total_transactions,
           SUM(
               CASE WHEN t.is_fraud = TRUE
                    THEN 1 ELSE 0
               END
           ) AS fraud_transactions,
           SUM(t.amount) AS total_amount,
           SUM(
               CASE WHEN t.is_fraud = TRUE
                    THEN t.amount ELSE 0
               END
           ) AS fraud_amount
    FROM fraud_analysis.merchants m
    INNER JOIN fraud_analysis.transactions t
        ON m.merchant_id = t.merchant_id
    WHERE t.status = 'Completed'
    GROUP BY m.category
)
SELECT category,
       total_transactions,
       fraud_transactions,
       total_amount,
       fraud_amount,
       ROUND(
           fraud_transactions * 100.0 /
           NULLIF(total_transactions, 0), 2
       ) AS fraud_rate
FROM category_summary
ORDER BY fraud_rate DESC;

-- Expected row count: 5

--Report 2 — Monthly transaction volume trend

WITH monthly_summary AS (
    SELECT DATE_TRUNC('month', transaction_date) AS month,
           COUNT(*) AS transaction_volume,
           SUM(amount) AS total_amount,
           SUM(
               CASE WHEN is_fraud = TRUE
                    THEN 1 ELSE 0
               END
           ) AS fraud_transactions
    FROM fraud_analysis.transactions
    WHERE status = 'Completed'
    GROUP BY DATE_TRUNC('month', transaction_date)
)
SELECT TO_CHAR(month, 'YYYY-MM') AS transaction_month,
       transaction_volume,
       total_amount,
       fraud_transactions,
       LAG(transaction_volume) OVER (
           ORDER BY month
       ) AS previous_month_volume,
       transaction_volume -
       LAG(transaction_volume) OVER (
           ORDER BY month
       ) AS volume_change
FROM monthly_summary
ORDER BY month;

-- Expected row count: 3

--Report 3 — Top 10 high-risk merchants

WITH merchant_summary AS (
    SELECT m.merchant_id,
           m.merchant_name,
           m.category,
           COUNT(*) AS total_transactions,
           SUM(
               CASE WHEN t.is_fraud = TRUE
                    THEN 1 ELSE 0
               END
           ) AS fraud_transactions,
           SUM(
               CASE WHEN t.is_fraud = TRUE
                    THEN t.amount ELSE 0
               END
           ) AS fraud_amount
    FROM fraud_analysis.merchants m
    INNER JOIN fraud_analysis.transactions t
        ON m.merchant_id = t.merchant_id
    WHERE t.status = 'Completed'
    GROUP BY m.merchant_id,
             m.merchant_name,
             m.category
),
risk_analysis AS (
    SELECT *,
           ROUND(
               fraud_transactions * 100.0 /
               NULLIF(total_transactions, 0), 2
           ) AS fraud_rate
    FROM merchant_summary
),
risk_ranking AS (
    SELECT *,
           ROW_NUMBER() OVER (
               ORDER BY fraud_rate DESC,
                        fraud_amount DESC,
                        merchant_id
           ) AS risk_rank
    FROM risk_analysis
    WHERE fraud_transactions > 0
)
SELECT risk_rank,
       merchant_id,
       merchant_name,
       category,
       total_transactions,
       fraud_transactions,
       fraud_amount,
       fraud_rate,
       CASE
           WHEN fraud_rate >= 50 THEN 'High Risk'
           WHEN fraud_rate >= 20 THEN 'Medium Risk'
           ELSE 'Low Risk'
       END AS risk_level
FROM risk_ranking
WHERE risk_rank <= 10
ORDER BY risk_rank;

-- row count: 10

--4. Final summary report
-- =====================================================
-- FINAL FRAUD ANALYSIS SUMMARY REPORT
-- =====================================================

SELECT
    (SELECT COUNT(*)
     FROM fraud_analysis.merchants) AS total_merchants,

    COUNT(*) AS total_transactions,

    COUNT(DISTINCT merchant_id) AS active_merchants,

    COUNT(*) FILTER (
        WHERE is_fraud = TRUE
    ) AS fraudulent_transactions,

    COUNT(*) FILTER (
        WHERE is_fraud = FALSE
    ) AS legitimate_transactions,

    SUM(amount) AS total_transaction_amount,

    COALESCE(
        SUM(amount) FILTER (
            WHERE is_fraud = TRUE
        ), 0
    ) AS total_fraud_amount,

    ROUND(
        COUNT(*) FILTER (WHERE is_fraud = TRUE)
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS overall_fraud_rate,

    ROUND(AVG(amount), 2) AS average_transaction_amount

FROM fraud_analysis.transactions
WHERE status = 'Completed';

----4) Combine everything into a single SQL script that can be run 
--from scratch (DROP IF EXISTS → CREATE → INSERT → queries) and produces a final summary report. 
--Done a the begining while creating the table and schemas
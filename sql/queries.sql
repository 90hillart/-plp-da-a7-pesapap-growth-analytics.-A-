
-- ============================================================
-- PESAPAP GROWTH ANALYTICS
-- SQL ANALYSIS — ASSIGNMENT 7
-- Database: pesapap.db
-- Tables: users, transactions, experiment
-- ============================================================



-- VALIDATION QUERY
-- Business question:
-- Are there missing values, duplicate transaction IDs,
-- invalid amounts, or transactions dated before signup?

SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT t.txn_id) AS unique_transaction_ids,
    COUNT(DISTINCT t.user_id) AS unique_users,
    SUM(
        CASE WHEN t.user_id IS NULL THEN 1 ELSE 0 END
    ) AS missing_user_ids,
    SUM(
        CASE WHEN t.amount IS NULL THEN 1 ELSE 0 END
    ) AS missing_amounts,
    SUM(
        CASE WHEN t.amount <= 0 THEN 1 ELSE 0 END
    ) AS non_positive_amounts,
    SUM(
        CASE
            WHEN u.user_id IS NULL THEN 1
            ELSE 0
        END
    ) AS unmatched_users,
    SUM(
        CASE
            WHEN DATE(t.txn_date) < DATE(u.signup_date) THEN 1
            ELSE 0
        END
    ) AS pre_signup_transactions
FROM transactions AS t
LEFT JOIN users AS u
    ON t.user_id = u.user_id;


-- ------------------------------------------------------------
-- QUESTION A
-- Business question:
-- What are the ten highest-value valid post-signup transactions?
-- ------------------------------------------------------------

SELECT
    t.txn_id,
    t.user_id,
    t.txn_date,
    t.product,
    t.amount
FROM transactions AS t
INNER JOIN users AS u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
ORDER BY t.amount DESC
LIMIT 10;

-- ------------------------------------------------------------
-- QUESTION B
-- Business question:
-- What are the transaction value, transaction count,
-- and average transaction value by county?
-- ------------------------------------------------------------

SELECT
    u.county,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM users AS u
INNER JOIN transactions AS t
    ON u.user_id = t.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.county
ORDER BY total_transaction_value DESC;


-- ------------------------------------------------------------
-- QUESTION C
-- Business question:
-- Which products have generated more than 200 valid
-- post-signup transactions?
-- ------------------------------------------------------------

SELECT
    t.product,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS total_transaction_value
FROM transactions AS t
INNER JOIN users AS u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY t.product
HAVING COUNT(t.txn_id) > 200
ORDER BY transaction_count DESC;


-- ------------------------------------------------------------
-- QUESTION D
-- Business question:
-- How do counties rank by total transaction value?
-- ------------------------------------------------------------

SELECT
    u.county,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    RANK() OVER (
        ORDER BY SUM(t.amount) DESC
    ) AS county_revenue_rank
FROM users AS u
INNER JOIN transactions AS t
    ON u.user_id = t.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.county
ORDER BY county_revenue_rank;


-- ------------------------------------------------------------
-- QUESTION E
-- Business question:
-- How many transactions fall into Large, Medium,
-- and Small transaction-value categories?
--
-- Classification:
-- Large  = KES 10,000 or more
-- Medium = KES 3,000 to below KES 10,000
-- Small  = below KES 3,000
-- ------------------------------------------------------------

WITH classified_transactions AS (
    SELECT
        txn_id,
        amount,
        CASE
            WHEN amount >= 10000 THEN 'Large'
            WHEN amount >= 3000 THEN 'Medium'
            ELSE 'Small'
        END AS transaction_category
    FROM transactions AS t
    INNER JOIN users AS u
        ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
)

SELECT
    transaction_category,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_transaction_value,
    ROUND(AVG(amount), 2) AS average_transaction_value
FROM classified_transactions
GROUP BY transaction_category
ORDER BY
    CASE transaction_category
        WHEN 'Large' THEN 1
        WHEN 'Medium' THEN 2
        ELSE 3
    END;


-- ------------------------------------------------------------
-- QUESTION F
-- Business question:
-- How does monthly transaction value change compared
-- with the previous month?
-- ------------------------------------------------------------

WITH monthly_revenue AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS monthly_transaction_value
    FROM transactions AS t
    INNER JOIN users AS u
        ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY STRFTIME('%Y-%m', t.txn_date)
),

monthly_comparison AS (
    SELECT
        transaction_month,
        monthly_transaction_value,
        LAG(monthly_transaction_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM monthly_revenue
)

SELECT
    transaction_month,
    ROUND(monthly_transaction_value, 2)
        AS monthly_transaction_value,
    ROUND(previous_month_value, 2)
        AS previous_month_value,
    ROUND(
        monthly_transaction_value - previous_month_value,
        2
    ) AS month_over_month_change,
    ROUND(
        100.0 *
        (monthly_transaction_value - previous_month_value)
        / NULLIF(previous_month_value, 0),
        2
    ) AS month_over_month_growth_pct
FROM monthly_comparison
ORDER BY transaction_month;




-- ------------------------------------------------------------
-- QUESTION G
-- Business question:
-- Which counties are growing, declining or stable
-- in monthly transaction value?
--
-- Techniques: CTE, CASE WHEN and LAG.
-- ------------------------------------------------------------

WITH county_monthly_value AS (
    SELECT
        u.county,
        STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS monthly_value
    FROM users AS u
    INNER JOIN transactions AS t
        ON u.user_id = t.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY
        u.county,
        STRFTIME('%Y-%m', t.txn_date)
),

county_trends AS (
    SELECT
        county,
        transaction_month,
        monthly_value,
        LAG(monthly_value) OVER (
            PARTITION BY county
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM county_monthly_value
)

SELECT
    county,
    transaction_month,
    ROUND(monthly_value, 2) AS monthly_value,
    ROUND(previous_month_value, 2) AS previous_month_value,
    CASE
        WHEN previous_month_value IS NULL
            THEN 'No previous month'
        WHEN monthly_value > previous_month_value
            THEN 'Growing'
        WHEN monthly_value < previous_month_value
            THEN 'Declining'
        ELSE 'Stable'
    END AS growth_status
FROM county_trends
ORDER BY county, transaction_month;


-- ------------------------------------------------------------
-- QUESTION H
-- Business question:
-- How does each product perform month by month,
-- and is its transaction value increasing or decreasing?
--
-- Techniques: CTE, CASE WHEN and LAG.
-- ------------------------------------------------------------

WITH product_monthly_value AS (
    SELECT
        t.product,
        STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS monthly_value
    FROM transactions AS t
    INNER JOIN users AS u
        ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY
        t.product,
        STRFTIME('%Y-%m', t.txn_date)
),

product_trends AS (
    SELECT
        product,
        transaction_month,
        monthly_value,
        LAG(monthly_value) OVER (
            PARTITION BY product
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM product_monthly_value
)

SELECT
    product,
    transaction_month,
    ROUND(monthly_value, 2) AS monthly_value,
    ROUND(previous_month_value, 2) AS previous_month_value,
    ROUND(
        monthly_value - previous_month_value,
        2
    ) AS value_change,
    CASE
        WHEN previous_month_value IS NULL
            THEN 'No previous month'
        WHEN monthly_value > previous_month_value
            THEN 'Growing'
        WHEN monthly_value < previous_month_value
            THEN 'Declining'
        ELSE 'Stable'
    END AS product_trend
FROM product_trends
ORDER BY product, transaction_month;

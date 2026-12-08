-- PesaPap Growth Analytics: SQL queries (SQLite)
-- Database: pesapap.db, built in pesapap_analysis.ipynb
-- Tables: users (PK user_id)
--         transactions (PK txn_id, FK user_id -> users.user_id)
--         experiment (PK user_id, FK user_id -> users.user_id)

-- Validation: how many transactions are dated before the user's signup date,
-- how many users are affected and how much value do they represent?
SELECT COUNT(*) AS invalid_txns,
       COUNT(DISTINCT t.user_id) AS users_affected,
       SUM(t.amount) AS invalid_value,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions), 1) AS pct_of_txns,
       ROUND(100.0 * SUM(t.amount) / (SELECT SUM(amount) FROM transactions), 1) AS pct_of_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date < u.signup_date;

-- Create clean_transactions: keep only transactions dated on or after signup
-- (run in the notebook with pd.read_sql + to_sql, the equivalent SQL is shown here)
CREATE TABLE clean_transactions AS
SELECT t.*
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;

-- a. How many new users signed up each month?
SELECT strftime('%Y-%m', signup_date) AS signup_month,
       COUNT(*) AS new_users
FROM users
GROUP BY signup_month
ORDER BY signup_month;

-- b. Which acquisition channel brought in the most users,
-- and what share of all signups did each channel bring?
SELECT acquisition_channel,
       COUNT(*) AS users,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM users), 1) AS pct_of_signups
FROM users
GROUP BY acquisition_channel
ORDER BY users DESC;

-- c. What are the number of transactions, total value and
-- average transaction value for each product?
SELECT product,
       COUNT(*) AS txns,
       SUM(amount) AS total_value,
       ROUND(AVG(amount), 0) AS avg_value
FROM clean_transactions
GROUP BY product
ORDER BY total_value DESC;

-- d. Which counties have more than 500 active users,
-- and what is their total transaction value?
SELECT u.county,
       COUNT(DISTINCT c.user_id) AS active_users,
       SUM(c.amount) AS total_value
FROM clean_transactions c
JOIN users u ON c.user_id = u.user_id
GROUP BY u.county
HAVING COUNT(DISTINCT c.user_id) > 500
ORDER BY total_value DESC;

-- e. How many users signed up but never made a valid transaction,
-- broken down by acquisition channel?
SELECT u.acquisition_channel,
       COUNT(*) AS inactive_users
FROM users u
LEFT JOIN clean_transactions c ON c.user_id = u.user_id
WHERE c.txn_id IS NULL
GROUP BY u.acquisition_channel
ORDER BY inactive_users DESC;

-- f. Who are the top 10 users by total transaction value?
SELECT u.user_id, u.county, u.acquisition_channel,
       COUNT(c.txn_id) AS txns,
       SUM(c.amount) AS total_value,
       RANK() OVER (ORDER BY SUM(c.amount) DESC) AS value_rank
FROM clean_transactions c
JOIN users u ON c.user_id = u.user_id
GROUP BY u.user_id, u.county, u.acquisition_channel
ORDER BY value_rank
LIMIT 10;

-- g. How did monthly transaction value change month over month,
-- and was each month a period of growth or decline?
WITH monthly AS (
    SELECT strftime('%Y-%m', txn_date) AS month, SUM(amount) AS total_value
    FROM clean_transactions
    GROUP BY month
),
lagged AS (
    SELECT month, total_value,
           LAG(total_value) OVER (ORDER BY month) AS prev_value
    FROM monthly
)
SELECT month, total_value, prev_value,
       ROUND(100.0 * (total_value - prev_value) / prev_value, 1) AS mom_growth_pct,
       CASE WHEN prev_value IS NULL THEN 'First month'
            WHEN month = '2026-06' THEN 'Incomplete month'
            WHEN total_value > prev_value THEN 'Growth'
            ELSE 'Decline' END AS trend
FROM lagged
ORDER BY month;

-- h. How did monthly active users (users with at least one valid
-- transaction in the month) change month over month?
WITH mau AS (
    SELECT strftime('%Y-%m', txn_date) AS month,
           COUNT(DISTINCT user_id) AS active_users
    FROM clean_transactions
    GROUP BY month
),
lagged AS (
    SELECT month, active_users,
           LAG(active_users) OVER (ORDER BY month) AS prev_users
    FROM mau
)
SELECT month, active_users, prev_users,
       active_users - prev_users AS change,
       CASE WHEN prev_users IS NULL THEN 'First month'
            WHEN month = '2026-06' THEN 'Incomplete month'
            WHEN active_users > prev_users THEN 'Growth'
            ELSE 'Decline' END AS trend
FROM lagged
ORDER BY month;

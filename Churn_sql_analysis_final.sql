CREATE DATABASE Churn;
USE Churn;

CREATE TABLE user_activity (
    activity_id INT,
    customer_id INT,
    event_date DATE,
    event_type VARCHAR(50)
);
CREATE TABLE Customers (
    customer_id INT,
    name VARCHAR(100),
    email VARCHAR(150),
    signup_date DATE,
    country VARCHAR(150)
);

CREATE TABLE transaction (
    transaction_id INT,
    customer_id INT,
    Amount Decimal(10,2),
    transaction_date DATE
);
SELECT COUNT(activity_id) FROM user_activity;
CREATE TABLE subscription (
    subscription_id INT,
    customer_id INT,
    plan_type VARCHAR(50),
    start_date DATE,
    end_date DATE, 
    status VARCHAR(50)
);

SELECT * FROM subscriptions LIMIT 5;

# Finding Financial churn (People who stopped paying):
WITH Fc AS(
WITH CTE AS(
SELECT customer_id
FROM subscriptions
GROUP BY customer_id
HAVING MAX(end_date) < DATE('2025-04-09'))
SELECT c.*
FROM customers c
INNER JOIN CTE 
ON CTE.customer_id = c.customer_id)
SELECT COUNT(*) AS Financial_churn, ROUND(COUNT(*)/50000*100,2) AS Financial_churn_rate  FROM Fc;

# Engagement churn (People who stopped logging in):
SELECT customer_id, MAX(event_date) as "last login"
FROM user_activity
WHERE event_type="login"
GROUP BY customer_id;

# Filter People who did not log in for 90+ days:
WITH Ec AS(
SELECT customer_id, MAX(event_date) as "last login"
FROM user_activity
WHERE event_type="login"
GROUP BY customer_id
HAVING MAX(event_date) < DATE('2025-03-09') - INTERVAL 90 DAY)
SELECT COUNT(*) AS Engagement_churn, ROUND(COUNT(*)/50000*100,2) AS Engagement_churn_rate  FROM Ec;

# Finding Silent churn (who pays but do not log in):
SELECT s.customer_id, MAX(ua.event_date) AS "Last Login"
FROM subscriptions s
JOIN user_activity ua
ON ua.customer_id = s.customer_id
WHERE ua.event_type="login"
GROUP BY s.customer_id
HAVING MAX(s.end_date) > DATE('2025-03-09');

# filter for 90+ days:
WITH Sc AS(
SELECT s.customer_id, MAX(ua.event_date) AS "Last Login"
FROM subscriptions s
LEFT JOIN user_activity ua
ON ua.customer_id = s.customer_id
WHERE ua.event_type="login"
GROUP BY s.customer_id
HAVING MAX(s.end_date) > DATE('2025-03-09')
AND (MAX(ua.event_date) < DATE('2025-03-09') - INTERVAL 90 DAY
OR MAX(ua.event_date) = NULL))
SELECT COUNT(*) AS Silent_churn, ROUND(COUNT(*)/50000*100,2) AS Silent_churn_rate  FROM Sc;





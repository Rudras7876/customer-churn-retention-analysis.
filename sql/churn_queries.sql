-- =====================================================
-- Customer Churn Analysis: SQL queries
-- Database: churn_db | Table: customers (7,043 rows)
-- =====================================================

USE churn_db;

-- ---------- Section A: Basic KPIs ----------

-- Q1: What is the overall churn rate?
SELECT
    COUNT(*) AS total_customers,
    SUM(Churn = 'Yes') AS churned_customers,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customers;

-- Q2: How much monthly revenue did we lose to churn?
SELECT
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END), 2) AS monthly_revenue_lost,
    ROUND(SUM(MonthlyCharges), 2) AS total_monthly_revenue,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END) * 100.0 / SUM(MonthlyCharges), 2) AS revenue_lost_pct
FROM customers;

-- Q3: Do churned customers pay more or less than customers who stayed?
SELECT
    Churn,
    COUNT(*) AS customers,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charge,
    ROUND(AVG(tenure), 1) AS avg_tenure_months
FROM customers
GROUP BY Churn;

-- ---------- Section B: Who is leaving? (segments) ----------

-- Q4: Churn rate by contract type
SELECT
    Contract,
    COUNT(*) AS customers,
    SUM(Churn = 'Yes') AS churned,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

-- Q5: Churn rate by tenure group
SELECT
    CASE
        WHEN tenure <= 12 THEN '0-12 months'
        WHEN tenure <= 24 THEN '13-24 months'
        WHEN tenure <= 48 THEN '25-48 months'
        ELSE '49+ months'
    END AS tenure_group,
    COUNT(*) AS customers,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY tenure_group
ORDER BY MIN(tenure);

-- Q6: Churn rate by payment method
SELECT
    PaymentMethod,
    COUNT(*) AS customers,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY PaymentMethod
ORDER BY churn_rate_pct DESC;

-- ---------- Section C: CTEs and window functions ----------

-- Q7: How risky is the "new + month-to-month + electronic check" profile? (CTE)
WITH segment AS (
    SELECT *,
        CASE
            WHEN Contract = 'Month-to-month'
             AND PaymentMethod = 'Electronic check'
             AND tenure <= 12
            THEN 'High-risk profile'
            ELSE 'Everyone else'
        END AS profile
    FROM customers
)
SELECT
    profile,
    COUNT(*) AS customers,
    SUM(Churn = 'Yes') AS churned,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END), 2) AS monthly_revenue_lost
FROM segment
GROUP BY profile;

-- Q8: Which internet service type churns the most?
SELECT
    InternetService,
    COUNT(*) AS customers,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY InternetService
ORDER BY churn_rate_pct DESC;

-- Q9: Which contract and internet service combinations lose the most revenue? (RANK window function)
WITH seg AS (
    SELECT
        Contract,
        InternetService,
        COUNT(*) AS customers,
        SUM(Churn = 'Yes') AS churned,
        ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END), 2) AS revenue_lost
    FROM customers
    GROUP BY Contract, InternetService
)
SELECT
    Contract,
    InternetService,
    customers,
    churned,
    revenue_lost,
    RANK() OVER (ORDER BY revenue_lost DESC) AS revenue_lost_rank
FROM seg
ORDER BY revenue_lost_rank;

-- Q10: In which month of tenure do customers leave? (cumulative window function)
WITH by_tenure AS (
    SELECT tenure, SUM(Churn = 'Yes') AS churned
    FROM customers
    GROUP BY tenure
)
SELECT
    tenure,
    churned,
    SUM(churned) OVER (ORDER BY tenure) AS cumulative_churned,
    ROUND(SUM(churned) OVER (ORDER BY tenure) * 100.0 / SUM(churned) OVER (), 2) AS cumulative_pct
FROM by_tenure
ORDER BY tenure;

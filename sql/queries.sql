-- Query 1: Overall churn rate and revenue lost
SELECT COUNT(*) AS total_customers,
       SUM(ChurnFlag) AS churned,
       ROUND(100.0 * SUM(ChurnFlag) / COUNT(*), 1) AS churn_pct,
       ROUND(SUM(CASE WHEN ChurnFlag = 1 THEN MonthlyCharges ELSE 0 END), 0) AS monthly_revenue_lost,
       ROUND(SUM(MonthlyCharges), 0) AS total_monthly_revenue
FROM telco;
-- Insight: Churn rate is 26.5% (1,869 of 7,043 customers), costing 139,131 of 456,117 monthly revenue.


-- Query 2: Churn by contract type
SELECT Contract,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct,
       ROUND(SUM(CASE WHEN ChurnFlag = 1 THEN MonthlyCharges ELSE 0 END), 0) AS monthly_revenue_lost
FROM telco
GROUP BY Contract
ORDER BY churn_pct DESC;
-- Insight: Month-to-month churn is 42.7% vs 2.8% for two-year contracts (~15x higher).
-- Insight: Month-to-month is ~55% of customers but ~87% of monthly revenue lost.

-- Query 3a: Churn by payment method
SELECT PaymentMethod,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct
FROM telco
GROUP BY PaymentMethod
ORDER BY churn_pct DESC;
-- Insight:  Electronic check customers churn at 45.3% vs 15-17% for automatic payments (~3x higher).

-- Query 3b: Churn by internet service
SELECT InternetService,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct
FROM telco
GROUP BY InternetService
ORDER BY churn_pct DESC;
-- Insight:  Fiber optic churns at 41.9% vs 19.0% for DSL (~2x higher); a question to investigate (price, quality, competition).

-- Query 4: Churn by tenure group
SELECT TenureGroup,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct,
       ROUND(SUM(CASE WHEN ChurnFlag = 1 THEN MonthlyCharges ELSE 0 END), 0) AS monthly_revenue_lost
FROM telco
GROUP BY TenureGroup
ORDER BY CASE TenureGroup
           WHEN '0-12' THEN 1
           WHEN '13-24' THEN 2
           WHEN '25-48' THEN 3
           ELSE 4 END;
-- Insight: First-year customers churn at 47.4% vs 9.5% for 49-72 months (~5x higher).
-- Insight: The 0-12 month group accounts for ~50% of monthly revenue lost.

-- Query 5: Add-on impact
SELECT 'TechSupport' AS addon, TechSupport AS has_addon,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct
FROM telco
GROUP BY TechSupport
UNION ALL
SELECT 'OnlineSecurity', OnlineSecurity,
       COUNT(*),
       ROUND(100.0 * AVG(ChurnFlag::numeric), 1)
FROM telco
GROUP BY OnlineSecurity
ORDER BY addon, has_addon;
-- Insight: Customers with OnlineSecurity or TechSupport churn at ~15% vs ~31% without (correlation, not proven causation).


-- Query 6: Churned vs retained profile
SELECT Churn,
       COUNT(*) AS customers,
       ROUND(AVG(MonthlyCharges), 1) AS avg_monthly_charge,
       ROUND(AVG(tenure), 1) AS avg_tenure
FROM telco
GROUP BY Churn;
-- Insight: Churned customers pay more (74.4 vs 61.3 avg monthly) and have far shorter tenure (18.0 vs 37.6 months).

-- Query 7: High-value, high-risk segments (CTE)
WITH segment AS (
  SELECT Contract, InternetService, TenureGroup,
         COUNT(*) AS customers,
         ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct,
         ROUND(AVG(MonthlyCharges), 1) AS avg_charge,
         ROUND(SUM(CASE WHEN ChurnFlag = 1 THEN MonthlyCharges ELSE 0 END), 0) AS revenue_lost
  FROM telco
  GROUP BY Contract, InternetService, TenureGroup
)
SELECT *
FROM segment
WHERE customers >= 30
ORDER BY revenue_lost DESC
LIMIT 10;
-- Insight: Month-to-month + Fiber optic + 0-12 months is the top segment: 916 customers, 70.2% churn, 53,178 monthly revenue lost (~38% of total).


-- Query 8: Rank contracts by churn within each internet service
WITH base AS (
  SELECT InternetService, Contract,
         COUNT(*) AS customers,
         ROUND(100.0 * AVG(ChurnFlag::numeric), 1) AS churn_pct
  FROM telco
  GROUP BY InternetService, Contract
)
SELECT InternetService, Contract, customers, churn_pct,
       RANK() OVER (PARTITION BY InternetService ORDER BY churn_pct DESC) AS churn_rank
FROM base
ORDER BY InternetService, churn_rank;
-- Insight: Month-to-month ranks #1 for churn in every internet service type (DSL 32.2%, Fiber 54.6%, No internet 18.9%), so contract type matters independently of the service.



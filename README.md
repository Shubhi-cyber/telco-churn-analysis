# Telco Customer Churn Analysis

**Live dashboard:** https://public.tableau.com/app/profile/shubhi.upadhyay4007/viz/TelcoChurnDashboard_17969123444710/TelcoCustomerChurnRetentionDashboard

## Key Insight
Month-to-month + Fiber optic customers in their first 12 months (916 customers) churn at 70.2% and account for ~38% of all monthly revenue lost. A 20% retention discount that cut their churn to 60% would add about 1,650 per month; the break-even discount at that level is ~25%.

## Problem Statement
Telecom companies lose revenue when customers leave. Which customers churn, how much revenue is at risk, and what retention offer is worth trying?

## Why I Chose This Project
I chose churn because it's one of the few analytics problems where the data connects directly to money. I wanted to practise going from raw data to an actual decision, not just making charts.
I picked a telecom dataset because contracts and monthly billing make churn easy to define, and the columns (contract type, tenure, payment method, add-ons) are things a retention team can actually act on. It's a well-known sample dataset, so I focused on what I did with it: I found the segment losing the most revenue, tested a discount scenario with a break-even calculation, and wrote down the limits of my own analysis.

## Dataset
IBM Telco Customer Churn (Kaggle): 7,043 customers, 21 columns. It is a sample dataset, not real company data.

## Tools
- Python (pandas, numpy, matplotlib, seaborn, scipy) for cleaning, EDA and statistical tests
- PostgreSQL for SQL analysis (CTEs, window functions)
- Tableau Public for the interactive dashboard

## Data Cleaning
- `TotalCharges` was stored as text because of 11 blank values. All 11 rows have tenure = 0 (brand-new customers not yet billed), so I converted the column to numeric and filled them with 0.
- `isnull()` did not catch these blanks because they were whitespace strings, so I checked using `str.strip()`.
- `SeniorCitizen` converted from 0/1 to No/Yes to match the other columns.
- Merged "No internet service" and "No phone service" into "No", since that information is already captured in `InternetService`.
- Created `ChurnFlag`, `TenureGroup`, `ChargeGroup` and `AddOnCount`.
- No duplicate rows or customer IDs; zero nulls after cleaning. Final dataset: 7,043 rows x 25 columns.

## Key Findings
1. Overall churn is 26.5% (1,869 of 7,043 customers), costing 139,131 of 456,117 monthly revenue (~30.5%). Churned customers pay more on average (74.4 vs 61.3) and have shorter tenure (18.0 vs 37.6 months).
2. Month-to-month customers churn at 42.7% vs 2.8% for two-year contracts (~15x higher). Month-to-month ranks first for churn in every internet service type.
3. First-year customers churn at 47.4% vs 9.5% for customers with 49-72 months of tenure.
4. Electronic check users churn at 45.3% (vs 15-19% for other payment methods); Fiber optic customers churn at 41.9% (vs 19.0% for DSL).
5. Customers with OnlineSecurity or TechSupport churn at ~15% vs ~31% without. OnlineBackup and DeviceProtection show a smaller gap (correlation, not proven causation).
6. Priority segment: Month-to-month + Fiber optic + 0-12 months = 916 customers, 70.2% churn, 53,178 monthly revenue lost (~38% of all losses).
7. Scenario: a 20% discount that cuts this segment's churn to 60% would add ~1,650 per month; break-even discount is ~25% at that churn level.
8. Chi-square tests show contract, payment method, internet service and tech support are all significantly related to churn (p < 0.001); contract has the strongest association.

## Dashboard
![Dashboard](dashboards/dashboard.png)

## Break-even Scenario
The Tableau dashboard includes two sliders (discount and churn after offer) so a manager can test different retention offers.

![Break-even](dashboards/breakeven.png)

## Recommendations
1. Offer a discount to move priority-segment customers from month-to-month to a 1-year plan.
2. Bundle OnlineSecurity or TechSupport for new customers.
3. Nudge electronic-check users toward automatic payment.

Full write-up: [memo.md](memo.md)

## Limitations
- Sample dataset; results may not match a real operator.
- Add-on and payment-method patterns are correlations, not proven causes.
- The break-even analysis uses monthly revenue only (no lifetime value or offer cost). "Churn after offer" is an assumption and needs an A/B test to confirm.
- The Tableau break-even chart uses rounded constants, so its numbers differ from Python by a few units (22,411 vs 22,407).

## Repo Structure
data/        raw and cleaned CSV
notebooks/   01_cleaning.ipynb, 02_eda.ipynb
sql/         queries.sql (8 queries with insights)
charts/      saved charts from the EDA
dashboards/  dashboard and break-even screenshots
memo.md      recommendation memo
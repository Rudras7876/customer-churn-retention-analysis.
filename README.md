# Customer Churn Analysis and Retention Budget Planner

**SQL + Python + Power BI | 7,043 telecom customers**

## Problem statement

A telecom company is losing customers every month, and each lost customer means lost recurring revenue. The company does not know which customers are likely to leave, why they leave, or how much revenue is at risk. Because of this, it either spends on retention offers for everyone or does nothing until the customer is already gone.

This project analyses customer data to find the main drivers of churn, predicts which customers are most likely to leave, and estimates the revenue at risk. SQL is used for churn KPIs and segment analysis, Python is used to build a churn prediction model and a cost-benefit analysis, and Power BI is used to build a dashboard for decision makers.

The final goal is to recommend which customers should receive a retention offer, how much budget is worth spending, and how much revenue the company can expect to save.

## Business questions

1. What is the overall churn rate, and how much monthly revenue is lost?
2. Which customer groups churn the most?
3. What factors drive churn?
4. Which customers are at highest risk?
5. Is a retention offer worth the cost, and what is the break-even point?

## Key findings

**What the SQL analysis showed**

- **26.5%** of customers churned (1,869 of 7,043), taking **30.5%** of monthly revenue ($139,131 of $456,117). Churners pay more per month (74.44 vs 61.27) and leave earlier (18 vs 37.6 months average tenure).
- **Month-to-month** contracts churn at **42.7%**, against 11.3% for one-year and 2.8% for two-year contracts. They account for 88% of all churners.
- **47%** of customers in their first year churn, falling to 9.5% after four years. **20% of all churners leave in month one.**
- **Electronic check** customers churn at 45.3% (15 to 19% for other payment methods). **Fiber optic** customers churn at 41.9% (19% for DSL).
- **Month-to-month fiber customers account for about 72% of all revenue lost to churn.**
- The profile "new + month-to-month + electronic check" is 13.5% of customers but has a **63% churn rate**.

**What the model showed**

- Logistic Regression: **recall 0.79**, precision 0.51, **AUC 0.845** (5-fold cross-validated). Random Forest scored the same (0.842), so the simpler model was kept.
- Clearest drivers: short tenure, month-to-month contract, fiber optic, electronic check, no online security or tech support.

**What the business analysis showed**

- Offering a retention deal to **everyone loses money**. Targeting only the model's high-risk customers earns a profit.
- Best cutoff **0.65**: target 2,089 customers (30% of the base), cost $208,900, revenue saved $353,901, **net profit $145,001** (about $1.70 returned per $1 spent).
- **Break-even:** the offer only needs to save **17.7%** of targeted churners to pay for itself.
- The best cutoff depends on offer cost and success rate, so it is a business decision, not a fixed number.

## Recommendations

1. **Fix the first year.** Add an onboarding and check-in programme for the first 3 months, when 32% of churners leave.
2. **Move customers off month-to-month.** Offer incentives for one-year and two-year contracts, starting with fiber customers.
3. **Promote online security and tech support**, since customers without them churn about 2.8 times more.
4. **Encourage automatic payment** instead of electronic check.
5. **Target retention offers by risk score**, not to everyone, and run a small A/B pilot first to measure the real save rate.

## How the three tools work together

| Step | Tool | What it does |
|---|---|---|
| 1 | Python (pandas) | Cleans the data and loads it into MySQL |
| 2 | SQL (MySQL) | Churn KPIs, segment analysis, CTEs and window functions |
| 3 | Python (scikit-learn) | Reads data back from MySQL, explores it, trains and checks the churn model |
| 4 | Python | Finds the best cutoff, compares strategies, tests assumptions |
| 5 | Power BI | Dashboard for managers (overview, risk and drivers, retention plan) |

## Assumptions and limitations

- Offer cost ($100 per customer), save rate (30%), and 12 months of revenue saved are **assumptions**, because the dataset does not contain them. A sensitivity table in the notebook tests other values.
- The profit result is a **backtest** on past data. A live offer list should include only customers who have not churned yet.
- Findings show **associations, not proven causes**.
- The dataset is a single snapshot, so there is no time trend.
- The dataset has no currency label, so amounts are shown in dollars.

## Dashboard

Power BI dashboard screenshots will be added here.

## Project structure

```
├── data/        Raw, cleaned, and scored customer files
├── notebook/    01_cleaning.ipynb, 02_analysis.ipynb
├── sql/         churn_queries.sql
└── README.md
```

## How to run

1. Download the **Telco Customer Churn** dataset (IBM sample data, available on Kaggle) into `data/`.
2. Run `notebook/01_cleaning.ipynb` to clean the data and load it into a MySQL database called `churn_db`.
3. Run the queries in `sql/churn_queries.sql`.
4. Run `notebook/02_analysis.ipynb` to build the model and the retention budget analysis.

**Tools:** MySQL, Python (pandas, scikit-learn, seaborn, matplotlib, SQLAlchemy), Power BI

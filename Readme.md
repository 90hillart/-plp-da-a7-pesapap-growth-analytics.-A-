# PLP Data Analysis Assignment 7 — PesaPap Growth Analytics

**Student:** Hilary Wekesa  
**GitHub:** [90hillart](https://github.com/90hillart)  
**Cohort:** 1 Million Devs for Africa Data Analysis Cohort  
**Project:** PesaPap Growth Analytics  
**Database:** SQLite (`pesapap.db`)  
**Dataset random seed:** 77

## 1. Project Overview

PesaPap is a fictional Kenyan digital-payments startup seeking to improve customer acquisition, engagement, transaction activity and conversion.

This project applies Python, Pandas, NumPy, SQLite and SQL to analyse customer behaviour, measure business performance, segment customers and evaluate an onboarding experiment.

The analysis uses three reproducibly generated datasets containing customer registration details, transaction activity and experiment outcomes.

### Project Objectives

- Validate customer, transaction and experiment data.
- Identify transactions occurring before customer signup.
- Build a relational SQLite database.
- Answer business questions using SQL.
- Develop a KPI scorecard and metric dictionary.
- Segment customers using Recency, Frequency and Monetary (RFM) analysis.
- Measure customer retention using signup cohorts.
- Evaluate an onboarding experiment using statistical tests and confidence intervals.
- Translate findings into actionable business recommendations.

## 2. Dataset Description

The project uses three generated CSV datasets.

| Dataset | Description | Records |
|---|---|---:|
| `users.csv` | Customer signup details, county and acquisition channel | 3,000 |
| `transactions.csv` | Customer payment transactions and amounts | 12,000 |
| `experiment.csv` | Experiment assignment and conversion outcomes | 3,000 |

All datasets are generated using NumPy's random generator with seed `77` to ensure reproducibility.

### Database Tables and Relationships

**Users**

Stores customer registration and acquisition information.

| Column | Description | Key |
|---|---|---|
| `user_id` | Unique customer identifier | Primary Key |
| `signup_date` | Customer registration date | |
| `county` | Customer county | |
| `acquisition_channel` | Referral, Social, Agent or Search | |

**Transactions**

Stores customer payment activity.

| Column | Description | Key |
|---|---|---|
| `txn_id` | Unique transaction identifier | Primary Key |
| `user_id` | Customer who made the transaction | Foreign Key |
| `txn_date` | Transaction date | |
| `product` | Payment product category | |
| `amount` | Transaction amount in KES | |

**Experiment**

Stores customer experiment assignments and conversion outcomes.

| Column | Description | Key |
|---|---|---|
| `user_id` | Customer identifier | Primary Key and Foreign Key |
| `group` | Experiment group A or B | |
| `converted` | Binary conversion outcome (0 or 1) | |

The `transactions.user_id` and `experiment.user_id` columns reference `users.user_id`.

### Entity Relationship

```text
                 USERS
              PK: user_id
                   |
           +-------+-------+
           |               |
           |               |
      TRANSACTIONS     EXPERIMENT
      PK: txn_id       PK/FK: user_id
      FK: user_id      group
      txn_date         converted
      product
      amount
```

One customer can have multiple transactions and one experiment assignment.

## 3. Data Quality and Validation

The analysis checks:

- Missing values and duplicate records.
- Primary-key uniqueness.
- Foreign-key integrity.
- Non-positive transaction amounts.
- Valid experiment group assignments.
- Binary conversion outcomes.
- Transactions dated before the associated customer's signup date.

The generated transaction dataset contains 12,000 records. After excluding transactions dated before customer signup, **8,263 valid post-signup transactions** remain for behavioural analysis.

Pre-signup transactions are retained in the source dataset but excluded from behavioural KPIs, RFM calculations and cohort analysis to avoid attributing activity to customers before registration.

## 4. SQL Analysis

The SQL analysis is implemented in `sql/queries.sql`.

It contains a validation query and eight business-question queries covering:

- Identification of the ten highest-value valid transactions.
- Transaction value, transaction count and average transaction value by county.
- Products with more than 200 valid transactions.
- County ranking using `RANK()`.
- Transaction classification using `CASE WHEN`.
- Monthly transaction value and month-over-month change using CTEs and `LAG()`.
- County-level monthly growth trends.
- Product-level monthly performance trends.

The queries demonstrate joins, filtering, aggregation, `HAVING`, window functions, CTEs and conditional logic.

## 5. KPI Scorecard and Metric Dictionary

The notebook defines five core performance indicators.

| KPI | Definition | Calculation |
|---|---|---|
| Total Transaction Value | Sum of all valid post-signup transaction amounts | `SUM(amount)` |
| Total Transactions | Count of valid post-signup transactions | `COUNT(DISTINCT txn_id)` |
| Active Users | Distinct users with at least one valid transaction | `COUNT(DISTINCT user_id)` |
| Average Transaction Value | Average amount per valid transaction | `SUM(amount) / COUNT(txn_id)` |
| Transactions per Active User | Average valid transaction count per active user | `Total Transactions / Active Users` |

### Observed KPI Results

<escape>| KPI | Result |
|---|---:|
| Total Transaction Value | KES 10,956,778 |
| Total Transactions | 8,263 |
| Active Users | 2,716 |
| Average Transaction Value | KES 1,326 |
| Transactions per Active User | 3.04 |</escape>

These figures represent generated transaction activity, not audited company revenue or accounting revenue.

### Monthly Performance

The notebook also calculates monthly transaction value, transaction count, active users and month-over-month change.

The observed monthly transaction values are:

| Month | Transaction Value (KES) |
|---|---:|
| January 2026 | 284,963 |
| February 2026 | 1,140,582 |
| March 2026 | 1,930,354 |
| April 2026 | 2,809,368 |
| May 2026 | 3,365,002 |
| June 2026 | 1,426,509 |

June's lower observed value should be interpreted cautiously because the generated transaction observation period ends during the month.

## 6. RFM Customer Segmentation

RFM analysis groups customers using three behavioural dimensions:

- **Recency:** How recently a customer transacted.
- **Frequency:** How often a customer transacted.
- **Monetary:** The total value of their transactions.

### Segment Counts

The notebook analysed **2,716 active customers**.

| Customer Segment | Customers |
|---|---:|
| Champions | 814 |
| Loyal Customers | 544 |
| At Risk | 544 |
| New/Low Engagement | 457 |
| Potential Loyalists | 357 |
| **Total** | **2,716** |

### Share of Transaction Value

| Segment | Transaction Value Share |
|---|---:|
| Champions | 44.33% |
| At Risk | 27.36% |
| Loyal Customers | 12.33% |
| Potential Loyalists | 10.10% |
| New/Low Engagement | 5.88% |

Champions contribute the largest share of transaction value. At-risk customers represent an important re-engagement opportunity because they account for 27.36% of transaction value.

## 7. Cohort Retention Analysis

Customers are grouped by signup month, and subsequent valid transaction activity is used to calculate retention.

The cohort analysis:

- Groups customers by their signup month.
- Measures subsequent monthly transaction activity.
- Calculates retention percentages.
- Presents the results in a retention table and heatmap.
- Flags incomplete observation periods.

Incomplete cohort cells are excluded from conclusions about customer loyalty because they do not represent fully observed retention periods.

## 8. A/B Experiment Analysis

The experiment evaluates whether the Group B onboarding treatment improves conversion compared with Group A.

### Hypotheses

- **Null hypothesis (H₀):** Group B does not improve conversion compared with Group A.
- **Alternative hypothesis (H₁):** Group B has a higher conversion rate than Group A.

### Observed Results

| Metric | Group A | Group B |
|---|---:|---:|
| Assigned users | 1,443 | 1,557 |
| Conversions | 151 | 215 |
| Conversion rate | 10.4643% | 13.8086% |

**Absolute conversion lift:** 3.3443 percentage points.

**Relative conversion lift:** 31.96%.

### Statistical Results

| Statistical Measure | Result |
|---|---:|
| Chi-square statistic | 7.8197 |
| Degrees of freedom | 1 |
| P-value | 0.005168 |
| 95% CI lower bound | 1.0139% |
| 95% CI upper bound | 5.6747% |

The p-value is below the 0.05 significance threshold. The confidence interval for the absolute conversion improvement is also entirely above zero.

The observed results therefore provide statistical evidence of higher conversion in Group B.

### Group Balance Assessment

The experiment allocation was not exactly equal:

- Group A: 1,443 users.
- Group B: 1,557 users.
- Allocation balance chi-square p-value: 0.0374.

The county and acquisition-channel distribution checks returned p-values of 0.6987 and 0.5758, respectively.

The unequal allocation should be investigated before making a full rollout decision. Statistical significance alone does not establish business profitability.

Before implementation, management should assess treatment costs, contribution margin, average transaction value, retention and operational capacity.

## 9. Headline Recommendation

The generated experiment shows a statistically significant conversion improvement in Group B, with a relative lift of 31.96%.

PesaPap should investigate the unequal experiment allocation, assess the financial implications of the treatment and consider a controlled rollout evaluation before full implementation.

For customer growth, marketing should protect the Champion segment while prioritising targeted re-engagement campaigns for At Risk customers.

These recommendations should be treated as analytical findings from synthetic data rather than evidence of actual company performance.

## 10. Repository Structure

```text
plp-da-a7-pesapap-growth-analytics/
│
├── README.md
├── generate_data.py
├── pesapap_analysis.ipynb
├── requirements.txt
├── .gitignore
│
├── sql/
│   └── queries.sql
│
└── reports/
    └── growth_memo.md
```

## 11. Technologies Used

- Python
- Pandas
- NumPy
- SQLite
- SQL
- SciPy
- Jupyter Notebook

## 12. Installation and Execution

### Clone the Repository

```bash
git clone https://github.com/90hillart/plp-da-a7-pesapap-growth-analytics.git
```

### Navigate into the Project

```bash
cd plp-da-a7-pesapap-growth-analytics
```

### Create a Virtual Environment

```bash
python -m venv .venv
```

### Activate on Windows

```powershell
.venv\Scripts\Activate.ps1
```

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Generate the Datasets

```bash
python generate_data.py
```

### Launch Jupyter Notebook

```bash
jupyter notebook
```

Open `pesapap_analysis.ipynb` and run all cells from beginning to end.

The notebook builds the SQLite database, executes SQL queries, calculates KPIs, performs RFM and cohort analysis, and evaluates the experiment.

## 13. Expected Deliverables

- `README.md` — Project documentation and headline findings.
- `generate_data.py` — Original PesaPap dataset generator.
- `sql/queries.sql` — Validation and eight business SQL queries.
- `pesapap_analysis.ipynb` — Reproducible analysis with outputs.
- `reports/growth_memo.md` — Management growth recommendation.
- `.gitignore` — Excludes generated CSV files and database files.
- `requirements.txt` — Python dependencies.

## 14. Final Submission

**Required repository:** `plp-da-a7-pesapap-growth-analytics`  
**GitHub owner:** `90hillart`  
**Repository URL:** https://github.com/90hillart/plp-da-a7-pesapap-growth-analytics

The repository should be public. Restart the notebook kernel, execute all cells from top to bottom, save the notebook with its outputs, and submit the repository URL through the PLP LMS.
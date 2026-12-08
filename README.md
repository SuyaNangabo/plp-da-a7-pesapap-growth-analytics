# PesaPap Growth Analytics

SQL and Python analysis for PesaPap, a Kenyan digital-payments start-up. The project builds a SQLite database from three CSV files, checks data quality, answers eight business questions in SQL, builds a KPI scorecard with a metric dictionary, segments customers (RFM and cohort retention) and evaluates an onboarding A/B test.

## Headline recommendation

**Roll out the simplified sign-up screen.** It raised onboarding conversion from 10.46% to 13.81% (+3.34 percentage points, +32% relative lift, chi-square p = 0.0061, 95% CI +1.01 to +5.67 points). At about 750 signups a month, that is about 25 more converted users and about KES 49,800 more in monthly transaction value.

## Repository structure

| File | Description |
|---|---|
| `pesapap_analysis.ipynb` | Main notebook: database build, data validation, SQL questions, KPI scorecard, RFM, cohort retention and A/B test |
| `sql/queries.sql` | All SQL queries, each with a comment stating the business question |
| `reports/growth_memo.md` | Memo to the Head of Growth: Result, Impact, Recommendation, Caveats |
| `generate_data.py` | Creates the three CSV files (fixed random seed 77, so results are reproducible) |
| `requirements.txt` | Python packages needed |
| `.gitignore` | Keeps the generated CSV files and the `.db` database out of the repository |

## Data and database design

`generate_data.py` creates three CSV files, which the notebook loads into `pesapap.db` with `pandas.to_sql`.

| Table | Rows | One row is | Primary key | Foreign key | Columns |
|---|---|---|---|---|---|
| `users` | 3,000 | one user | `user_id` | none | user_id, signup_date, county, acquisition_channel |
| `transactions` | 12,000 | one transaction | `txn_id` | `user_id` → `users.user_id` | txn_id, user_id, txn_date, product, amount (KES) |
| `experiment` | 3,000 | one user in the onboarding test | `user_id` | `user_id` → `users.user_id` | user_id, group (A or B), converted (1 or 0) |
| `clean_transactions` | 8,263 | one valid transaction | `txn_id` | `user_id` → `users.user_id` | same as transactions, created in the notebook |

- Signups: 1 January to 30 April 2026
- Transactions: 15 January to 13 June 2026 (June is an incomplete month)
- Counties: Nairobi, Mombasa, Kisumu, Nakuru, Eldoret
- Products: Airtime, Bill Pay, Send Money, Merchant Pay

## Data quality issue

**3,737 transactions (31.1%, KES 5,022,531, from 1,749 users) are dated before the user's signup date.** A user cannot transact before their account exists, and the data does not show which date is wrong. These transactions were excluded and all analysis uses `clean_transactions` (8,263 valid transactions, KES 10,956,778). This keeps the figures conservative. The issue should be reported to the data engineering team.

## Business questions answered in SQL

| # | Question | SQL used |
|---|---|---|
| a | How many new users signed up each month? | `strftime`, GROUP BY |
| b | Which acquisition channel brought in the most users, and what share? | GROUP BY, subquery |
| c | Transactions, total value and average value per product | COUNT, SUM, AVG |
| d | Which counties have more than 500 active users, and their total value? | JOIN, COUNT(DISTINCT), HAVING |
| e | How many users never made a valid transaction, by channel? | LEFT JOIN, IS NULL |
| f | Top 10 users by total transaction value | JOIN, RANK() OVER |
| g | Month-over-month change in transaction value | CTE, LAG(), CASE WHEN |
| h | Month-over-month change in monthly active users | CTE, LAG(), CASE WHEN |

## Key results

| KPI | Value |
|---|---|
| Signups | 3,000 |
| Active users (at least one valid transaction) | 2,716 |
| Activation rate | 90.5% |
| Total transaction value | KES 10,956,778 |
| Average transaction value | KES 1,326 |
| Monthly active users, May 2026 | 1,690 |
| Month-over-month value growth, May 2026 | +19.8% |
| Retention, April to May | 57.2% |

- **Growth:** transaction value grew every full month, from KES 284,963 in January to KES 3,365,002 in May, but growth is slowing (+45.5% in April, +19.8% in May).
- **Products:** Send Money is the largest product (KES 3.82M). Average values are similar across products (KES 1,296 to 1,355).
- **Counties:** Mombasa leads (591 active users, KES 2.44M). Eldoret is the only county below 500 active users.
- **RFM:** 410 Champions (15% of active users) bring 30% of value. Loyal and Champions together are 39% of users but 64% of value.
- **Cohorts:** 52% to 58% of each cohort stays active in each later month, and this rate is stable.
- **Experiment:** groups were balanced by county and channel (p = 0.699 and p = 0.576). Conversion was 10.46% for A and 13.81% for B (p = 0.0061).

## How to run

1. Open `pesapap_analysis.ipynb` in Google Colab (or Jupyter).
2. Click **Runtime → Run all**.
3. The notebook downloads `generate_data.py` from this repository if it is not already present, runs it to create the CSV files, builds `pesapap.db`, and runs every query and analysis.

To run locally:

    pip install -r requirements.txt
    python generate_data.py
    jupyter notebook pesapap_analysis.ipynb

The CSV files and database are not stored in the repository. They are recreated each time by `generate_data.py`, which uses a fixed seed, so the results are always the same.

## Tools

Python (pandas, NumPy, SciPy), SQLite (`sqlite3`), Google Colab, GitHub.

## Author

Brenda Suya, PLP Data Analytics

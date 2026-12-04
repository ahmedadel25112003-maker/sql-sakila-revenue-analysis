# Sakila Revenue Analysis (MySQL)

End-to-end SQL analysis of the Sakila DVD rental database: explore, profile, clean, shape, analyze, and report. The focus is on checking the data before analyzing it, and reconciling every total against an independent number.

## Key results

| Metric | Value |
|---|---|
| Total revenue | 67,416.51 (16,049 payments, 599 customers) |
| Revenue from returned rentals | 99.22% |
| Top 10 customers' share of revenue | 2.84% (spending is spread evenly) |
| Best / weakest category by revenue | Sports 5,314.21 (7.88%) / Music 3,417.72 (5.07%) |

Revenue means the sum of payment amounts. No product cost exists in the data, so no profit is reported.

## Business questions

1. Monthly revenue, running total, and change vs the previous month (two scenarios, see below).
2. Revenue and payments by rental status (returned, not returned, no rental).
3. Top customers by revenue, and customers with no payments.
4. Top film in each category (window functions).
5. Query plans for filter and join queries (`EXPLAIN`).
6. Total revenue per category.
7. Customer spending concentration.

## Data issues found and how they were handled

| Finding | Decision |
|---|---|
| No payments from 2005-09 to 2006-01; 2005-05 and 2006-02 are partial months | Two scenarios for the monthly trend (below) |
| 5 payments (9.95) have no linked rental | Kept in total revenue; the analysis view uses `LEFT JOIN` so they are not silently dropped; excluded only from category-level revenue |
| 24 payments with amount 0.00 | Kept: real source data |
| 183 rentals not returned | Kept: a valid state, used in Q2 |

### Why two scenarios for Q1?
A month-over-month comparison across the data gap would place 2006-02 (182 payments) right after 2005-08 (5,687 payments) and show a false drop of about 95%.

- **Scenario A (official):** 2005-05 to 2005-08 only. Running total ends at 66,902.33.
- **Scenario B (supplementary):** all five months, partial months flagged, and the month-over-month change is `NULL` across the gap. Running total ends at 67,416.51.

The two totals differ by 514.18, which is exactly the 2006-02 revenue.

## Reconciliation checks

| Check | Result |
|---|---|
| View total equals payment table total | 67,416.51 = 67,416.51 |
| Category revenue equals total minus payments without a rental | 67,406.56 = 67,416.51 - 9.95 |
| Rental status groups sum to total payments | 5 + 183 + 15,861 = 16,049 |
| Scenario A vs B | differ by 514.18 |

## Images

### Table relationships (EER diagram)
![EER diagram of the tables used](03_outputs/Images/eer_diagram.png)

### Q1: monthly revenue, running total, and change (Scenario A)
![Monthly revenue Scenario A](03_outputs/Images/q1_monthly_scenario_a.png)

### Q2: revenue by rental status
![Revenue by rental status](03_outputs/Images/q2_rental_status.png)

### Q6: revenue per category
![Revenue per category](03_outputs/Images/q6_category_revenue.png)

## Folder structure

```
sql-sakila-revenue-analysis/
├── 01_raw_data/
│   └── sakila-db/                  # official Sakila sample database
├── 02_sql_scripts/
│   ├── 01_Explore/01_explore.sql
│   ├── 02_profiling/
│   │   ├── 02_profiling.sql
│   │   └── profiling_notes.md
│   ├── 03_Cleaning/03_cleaning.sql
│   ├── 04_ShapingViews/04_shapingviews.sql
│   └── 05_analysis/
│       ├── 05_analysis-q2_to_q7.sql
│       ├── 05_analysis-scenario_a-q1_monthly.sql
│       └── 05_analysis-scenario_b-q1_monthly.sql
├── 03_outputs/
│   ├── executive_summary.md
│   ├── KPIs.md
│   └── Images/
└── README.md
```

Start with `03_outputs/executive_summary.md` for the findings, and `02_sql_scripts/02_profiling/profiling_notes.md` for the data issues.

## SQL features used
`JOIN` / `LEFT JOIN` (including anti-join), `GROUP BY` / `HAVING`, `CASE`, CTEs, window functions (`SUM() OVER`, `LAG`, `RANK`, `ROW_NUMBER`), views, `EXPLAIN`.

## How to reproduce
1. Install MySQL 8 and MySQL Workbench.
2. Load the Sakila sample database from `01_raw_data/sakila-db` (schema file first, then data file). Source: https://dev.mysql.com/doc/index-other.html
3. Run the SQL files in `02_sql_scripts` in folder order (01 to 05). `04_ShapingViews/04_shapingviews.sql` creates `v_payment_details`, the view used by the analysis files.

## How this project was built
I built this project as a learning exercise, following a structured workflow (explore, profile, clean, shape, analyze, report). I used an AI assistant as a guide to explain concepts and review my work, and I ran and checked every query myself against the database.

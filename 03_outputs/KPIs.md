# KPIs - Sakila (Project 1)

Revenue = SUM(payment.amount). No product cost is available, so no profit figures.

## Headline KPIs

| KPI | Value |
|---|---|
| Total revenue | 67,416.51 |
| Total payments | 16,049 |
| Average payment | 4.20 |
| Customers | 599 (all with at least one payment) |
| Rentals | 16,044 (15,861 returned, 183 not returned) |
| Zero-amount payments | 24 |
| Payments without a rental | 5 (9.95) |
| Revenue with a category | 67,406.56 |

## Q1 - Monthly revenue

Scenario A (official, continuous months only)

| Month | Payments | Revenue | Running total | Change vs previous |
|---|---|---|---|---|
| 2005-05 (partial) | 1,157 | 4,824.43 | 4,824.43 | NULL |
| 2005-06 | 2,312 | 9,631.88 | 14,456.31 | +4,807.45 |
| 2005-07 | 6,711 | 28,373.89 | 42,830.20 | +18,742.01 |
| 2005-08 | 5,687 | 24,072.13 | 66,902.33 | -4,301.76 |

Note: the June vs May change is affected by May being a partial month.

Scenario B (supplementary, all months)

| Month | Status | Revenue | Running total | Change vs previous |
|---|---|---|---|---|
| 2005-05 | partial | 4,824.43 | 4,824.43 | NULL |
| 2005-06 | full | 9,631.88 | 14,456.31 | +4,807.45 |
| 2005-07 | full | 28,373.89 | 42,830.20 | +18,742.01 |
| 2005-08 | full | 24,072.13 | 66,902.33 | -4,301.76 |
| 2006-02 | partial | 514.18 | 67,416.51 | NULL (gap before it) |

The two scenarios differ by 514.18, the revenue of 2006-02.

## Q2 - Revenue by rental status

| Status | Payments | Revenue | Share |
|---|---|---|---|
| returned | 15,861 | 66,888.39 | 99.22% |
| not_returned | 183 | 518.17 | 0.77% |
| no_rental | 5 | 9.95 | 0.01% |

## Q3 - Top 10 customers by revenue

| Rank | Customer | ID | Payments | Revenue |
|---|---|---|---|---|
| 1 | Karl Seal | 526 | 45 | 221.55 |
| 2 | Eleanor Hunt | 148 | 46 | 216.54 |
| 3 | Clara Shaw | 144 | 42 | 195.58 |
| 4 | Rhonda Kennedy | 137 | 39 | 194.61 |
| 5 | Marion Snyder | 178 | 39 | 194.61 |
| 6 | Tommy Collazo | 459 | 38 | 186.62 |
| 7 | Wesley Bull | 469 | 40 | 177.60 |
| 8 | Tim Cary | 468 | 39 | 175.61 |
| 9 | Marcia Dean | 236 | 42 | 175.58 |
| 10 | Ana Bradley | 181 | 34 | 174.66 |

Customers without any payment: 0.

## Q4 - Top film in each category

| Category | Top film | Revenue |
|---|---|---|
| Action | FOOL MOCKINGBIRD | 175.77 |
| Animation | DOGMA FAMILY | 178.70 |
| Children | BACKLASH UNDEFEATED | 158.81 |
| Classics | STEEL SANTA | 141.77 |
| Comedy | ZORRO ARK | 214.69 |
| Documentary | WIFE TURN | 223.69 |
| Drama | TORQUE BOUND | 198.72 |
| Family | RANGE MOONWALKER | 179.73 |
| Foreign | INNOCENT USUAL | 191.74 |
| Games | MASSACRE USUAL | 179.70 |
| Horror | LOLA AGENT | 159.76 |
| Music | TELEGRAPH VOYAGE | 231.73 |
| New | MAIDEN HOME | 163.76 |
| Sci-Fi | GOODFELLAS SALUTE | 209.69 |
| Sports | SATURDAY LAMBS | 204.72 |
| Travel | BUCKET BROTHERHOOD | 180.66 |

No category has a tie for first place. A category's top film says nothing about the category's total revenue (see Q6).

## Q5 - Query plans (EXPLAIN)

| Query | Access type | Index | Rows read |
|---|---|---|---|
| Payments of one customer | ref | idx_fk_customer_id | 45 |
| Payment-to-rental join (one customer) | ref, then eq_ref | idx_fk_customer_id, then PRIMARY | 45, then 1 per payment |
| Filter on amount > 10 | ALL (full scan) | none | about 16,086 (estimate) |

No index is proposed: at 16K rows the full scan is acceptable, and index creation is a decision for the database owner.

## Q6 - Revenue per category

| Category | Payments | Revenue | Share |
|---|---|---|---|
| Sports | 1,179 | 5,314.21 | 7.88% |
| Sci-Fi | 1,101 | 4,756.98 | 7.06% |
| Animation | 1,166 | 4,656.30 | 6.91% |
| Drama | 1,060 | 4,587.39 | 6.81% |
| Comedy | 941 | 4,383.58 | 6.50% |
| Action | 1,112 | 4,375.85 | 6.49% |
| New | 940 | 4,351.62 | 6.46% |
| Games | 969 | 4,281.33 | 6.35% |
| Foreign | 1,033 | 4,270.67 | 6.34% |
| Family | 1,096 | 4,226.07 | 6.27% |
| Documentary | 1,050 | 4,217.52 | 6.26% |
| Horror | 846 | 3,722.54 | 5.52% |
| Children | 945 | 3,655.55 | 5.42% |
| Classics | 939 | 3,639.59 | 5.40% |
| Travel | 837 | 3,549.64 | 5.27% |
| Music | 830 | 3,417.72 | 5.07% |
| **Total** | **16,044** | **67,406.56** | **100%** |

## Q7 - Customer spending concentration

| Group | Revenue | Share of total |
|---|---|---|
| Top 10 customers | 1,912.96 | 2.84% |
| Top 60 customers (about 10% of 599) | 9,652.01 | 14.32% |
| All customers | 67,416.51 | 100% |

## Reconciliation checks

| Check | Result |
|---|---|
| View total = payment total | 67,416.51 = 67,416.51 |
| Category revenue = total - payments without rental | 67,406.56 = 67,416.51 - 9.95 |
| Rental status payments sum to total | 5 + 183 + 15,861 = 16,049 |
| Scenario A vs B | differ by 514.18 (2006-02 revenue) |

# Profiling Notes - Sakila

## Scope
- Revenue = SUM(payment.amount). Row grain = one payment.
- No product cost exists, so we report revenue, never profit.

## Findings
- Payments: 16,049 | Total revenue: 67,416.51 | Average payment: 4.20
- Period: 2005-05-24 to 2006-02-14
- Months present: 2005-05, 2005-06, 2005-07, 2005-08, 2006-02
  (no data for 2005-09 to 2006-01)
- Partial months: 2005-05 (starts on the 24th), 2006-02 (ends on the 14th)
- Amount range: 0.00 to 11.99 | 24 zero-amount payments
- Payments without a rental: 5, total amount 9.95
- Rentals: 16,044 | returned: 15,861 | not returned: 183
- Each rental has exactly one payment
- Customers without payments: 0 (all 599 have payments)
- Films without a category: 0 (one category per film)

## Cleaning decisions
- Zero-amount payments: kept (real source data).
- Payments without a rental: kept in total revenue; isolated for reconciliation.
- Not-returned rentals: kept (valid state, basis of Q2).
- No data is modified in this project.

## Reconciliation target
- Category-level revenue = 67,416.51 - 9.95 = 67,406.56 (confirmed in Q6)

## Analysis scenarios (Q1 only)

Why two scenarios? The monthly trend (Q1) compares each month with the
previous one. The data has a 5-month gap (2005-09 to 2006-01) and two
partial months, so a naive month-over-month comparison would put
2006-02 (182 payments) right after 2005-08 (5,687 payments) and show a
false collapse of about 95%. Two ways of handling this were built and
both were kept.

- Scenario A (official): monthly trend covers 2005-05 to 2005-08 only.
  2006-02 is excluded because it is partial and follows the gap.
  2005-05 is kept as the baseline but flagged as partial; the June vs
  May change is affected by this. Running total ends at 66,902.33.
- Scenario B (supplementary): all five months kept, partial months
  flagged, and the month-over-month change is NULL when the previous
  month in the table is not the month immediately before. Running total
  ends at 67,416.51, matching total revenue.

| | Scenario A | Scenario B |
|---|---|---|
| Months | 4 (2005-05 to 2005-08) | 5 (adds 2006-02) |
| Final running total | 66,902.33 | 67,416.51 |
| 2006-02 | excluded | kept, flagged partial, change = NULL |

The difference between the two totals is 514.18, which is exactly the
2006-02 revenue.

Q2-Q7 use the full dataset and are identical under both scenarios.

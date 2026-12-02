# Executive Summary - Sakila Rental Revenue Analysis

## Overview
This analysis covers 16,049 payments from 599 customers between
2005-05-24 and 2006-02-14, totalling **67,416.51** in revenue
(average payment 4.20). The data contains revenue only, with no product
cost, so no profit figures are reported.

## Key findings

1. **Revenue is concentrated in the summer of 2005.** July was the
   strongest month (28,373.89), followed by August (24,072.13). Revenue
   grew from May to July and declined in August (-4,301.76).
2. **Almost all revenue comes from returned rentals.** Returned rentals
   account for 99.22% (66,888.39). 183 rentals (518.17, 0.77%) were not
   returned, and 5 payments (9.95) have no linked rental.
3. **Customer spending is evenly spread.** The top customer, Karl Seal,
   spent 221.55. The top 10 customers generate only 2.84% of revenue,
   and the top 60 customers (about 10% of the base) generate 14.32%.
   There is no dependence on a few large customers. Every customer has
   at least one payment.
4. **Category revenue is balanced.** Sports leads with 5,314.21 (7.88%)
   and Music is last with 3,417.72 (5.07%). The spread between the best
   and worst category is moderate, and Sports leads second place
   (Sci-Fi, 4,756.98) by 557.23.
5. **Top film per category varies widely in value.** Leaders range from
   141.77 (Classics: STEEL SANTA) to 231.73 (Music: TELEGRAPH VOYAGE).
   The category with the best single film (Music) is the category with
   the lowest total, so one strong title does not make a strong category.
6. **Query performance is adequate.** Customer lookups and the
   payment-to-rental join use existing indexes; filtering on amount scans
   the whole payment table (about 16K rows), which is acceptable at this size.

## Data limitations

- **Gap in the data:** there are no payments from 2005-09 to 2006-01.
  2005-05 (starts on the 24th) and 2006-02 (ends on the 14th) are
  partial months.
- **Two ways of reading the monthly trend.** A month-over-month
  comparison across the gap would show a misleading drop of about 95%
  (2006-02 vs 2005-08). We therefore report two scenarios:
  - *Scenario A (official):* 2005-05 to 2005-08 only; total 66,902.33.
  - *Scenario B (supplementary):* all five months, partial months
    flagged, no comparison across the gap; total 67,416.51.
  The two totals differ by 514.18, the revenue of 2006-02.
  The June vs May increase is partly explained by May being partial.
- **No profit:** product cost is not available.
- **Small differences by design:** 5 payments (9.95) have no rental, so
  category-level revenue is 67,406.56 rather than 67,416.51.
- **Zero-amount payments:** 24 payments have an amount of 0.00. They
  were kept as real source data; they count as payments but add no revenue.

## Recommendations

- Treat the monthly trend as covering May to August 2005 only; do not
  draw seasonal conclusions from the missing months.
- Investigate the 183 unreturned rentals operationally; their effect on
  revenue cannot be measured without cost data.
- Obtain product cost data before any profitability analysis.
- No index is recommended at the current table size.

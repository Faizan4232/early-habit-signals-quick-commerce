# Data Quality Report

## Project
Early Habit Signals in Quick-Commerce

## Dataset
Instacart Market Basket Analysis

## Database
PostgreSQL - quick_commerce

## Execution Date
2026-12-23 11:49:13

## Executive Summary

| Metric | Result |
|---|---:|
| Total automated tests | 20 |
| Passed tests | 20 |
| Failed tests | 0 |
| Test pass rate | 100% |

## Automated Validation Results

| ID | Test | Expected | Actual | Status |
|---:|---|---:|---:|---|
| 1 | Department row count | 21 | 21 | PASS |
| 2 | Aisle row count | 134 | 134 | PASS |
| 3 | Product row count | 49688 | 49688 | PASS |
| 4 | Order row count | 3421083 | 3421083 | PASS |
| 5 | Historical purchase row count | 32434489 | 32434489 | PASS |
| 6 | Training purchase row count | 1384617 | 1384617 | PASS |
| 7 | Unique customer count | 206209 | 206209 | PASS |
| 8 | Unexpected NULL order gaps | 0 | 0 | PASS |
| 9 | Invalid first-order gaps | 0 | 0 | PASS |
| 10 | Invalid order values | 0 | 0 | PASS |
| 11 | Empty product names | 0 | 0 | PASS |
| 12 | Duplicate customer order sequences | 0 | 0 | PASS |
| 13 | Orphan product departments | 0 | 0 | PASS |
| 14 | Orphan product aisles | 0 | 0 | PASS |
| 15 | Invalid historical purchase partitions | 0 | 0 | PASS |
| 16 | Invalid training purchase partitions | 0 | 0 | PASS |
| 17 | Invalid customer order histories | 0 | 0 | PASS |
| 18 | Invalid final order partition count | 0 | 0 | PASS |
| 19 | Invalid first three order partitions | 0 | 0 | PASS |
| 20 | Invalid first-order reorder flags | 0 | 0 | PASS |

## Detailed Validation

Additional duplicate, referential integrity,
basket consistency and reorder-history checks
are available in sql/03_data_quality.sql.

## Missing Value Treatment

The initial validation identified 206,209
missing order gaps, all corresponding to
customers' first orders.

These are expected missing values and
must not be replaced with zero or averages.

## Dataset Limitations

- No product prices or revenue information.
- No actual calendar dates.
- Order gaps are capped at 30 days.
- Test order product details are unavailable.
- Customers have at least four recorded orders.
- True customer churn cannot be directly measured.
- Observational associations do not establish causality.

## Analytical Approach

Preserve the original raw data.

Calculate early customer features using only
the first three orders.

Use subsequent orders to measure future
customer engagement without data leakage.

## Conclusion

The automated test pass rate measures compliance
with the selected core validation rules.

Any failed tests must be investigated before
the analytical phase begins.


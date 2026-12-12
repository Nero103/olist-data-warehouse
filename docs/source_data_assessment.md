# Olist Data Warehouse: Source Data Assessment — Initial Findings (Orders, Order Items, Payments)

## 1. Purpose

The purpose of source data profiling is to evaluate the structure, quality, and relational integrity of the Olist datasets before warehouse ingestion. This assessment identifies candidate primary keys, potential relationships, missing values, and transformation requirements that will inform the warehouse architecture and dimensional model.

## 2. Source Dataset Overview

| Dataset | Record count | Candidate primary key | Grain |
|---|---:|---|---|
| Orders | 99441 | `order_id` | One row per order |
| Order Items | 112650 | `order_id` + `order_item_id` | One row per order item |
| Order Payments | 103886 | `order_id` + `payment_sequential` | One row per payment sequence |

## 3. Primary Key Validation

Candidate primary keys were evaluated for uniqueness and completeness using pandas. The Orders dataset was evaluated using order_id, while Order Items and Order Payments were evaluated using the composite keys (`order_id`, `order_item_id`) and (`order_id`, `payment_sequential`), respectively. All three candidate keys had zero duplicates and zero missing key values in the current source extracts.

| Dataset | Duplicate candidate keys | Missing key values |
|---|---:|---:|
| Orders | 0 | 0 |
| Order Items | 0 | 0 |
| Payments | 0 | 0 |

## 4. Referential Integrity Findings

The following are full outer joins with Orders on the left and `indicator=True`

### Orders and Order Items

| Join result | Rows | Interpretation |
|---|---:|---:|
| both | 112,650 | Order Item records successfully matched |
| left_only | 775 | Orders without matching items |
| right_only | 0 | No orphaned order items |

### Orders and Payments

| Join result | Rows | Interpretation |
|---|---:|---:|
| both | 103,886 | Payment records successfully matched |
| left_only | 1 | One order without payments |
| right_only | 0 | No orphaned payments |

## 5. Data Quality Observations

Within the unmatched records of Order-Order items, I noticed the `order_status` were unavailable (603), canceled (164), created (5), invoiced (2), shipped (1). This was interesting, as it revealed 8 orders that were ether created, invoiced, or shipped. This could imply something operational or reflect incomplete historical extract and would need further evaluation, so will be kept for additional analyses.

Likewise, regarding the 1 unmatched record with Orders-Order Payment, extracting that record in the outer join revealed a delivered order without a corresponding payment record. When pulling said record up in the Order Items by `order_id`, it appears there are three order-item records associated with a single delivered orde, each carrying `price`, `freight_value`, and `shipping_limit_date` totaling inT R$134.97 in item prices and R$8.49 in freigh. This will be kept as well for potential operational process analyses.

## 6. Proposed Warehouse Design Implications

**Bronze Layer** (Preserve Raw Anomalies)

* Load all 99,441 Orders, 112,650 Order Items, and 103,886 Order Payments without filtering out edge cases.
* Keep the 775 orders without items and the 1 delivered order without payment intact to support operational investigations and full lineage.
* Add ingestion metadata of source filename, ingestion timestamp, and vatch indentfier.

**Silver Layer** (Enforce Integrity & Flag Edge Cases)

* Implement explicit data quality checks for uniqueness on order_id (Orders), order_id + order_item_id (Items), and order_id + payment_sequential (Payments).
* Preserve all source orders in the Silver layer, validate their relationships with order items and payments, and generate flags identifying missing related records
* Keep Order Items at the line-item grain and Order Payments at proposed grain to prevent fan-out duplication before aggregation.

**Gold Layer** (Business-Ready Modeling)

| Gold fact table | Grain |
|---|---|
| `fact_orders` | One row per order |
| `fact_order_items` | One row per order item |
| `fact_payments` | One row per payment sequence |

* Model fact_order_items, include fact_orders, and fact_payments separately to avoid double counting the R$134.97 item total across multiple payment rows.
* Define metric-specific inclusion rules for executive reporting. Completed-sales metrics may exclude canceled and unavailable orders, while operational dashboards should retain them for cancellation, availability, and fulfillment analysis. Flagged anomalies should remain accessible through an Operational Exceptions mart.

## 7. Outstanding Questions

1. Why does one delivered order have three order items but no payment record?
2. Are the eight created, invoiced, or shipped orders without items genuine operational exceptions or incomplete source records?
3. How should we distinguish recorded order value from recorded payment revenue?
4. How should payment installments and multiple payment sequences affect financial metrics?
5. Do Customers and Products contain missing or orphaned relationships?
6. Which operational statuses should qualify for each executive KPI?
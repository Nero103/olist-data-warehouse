# Olist Data Warehouse: Source Data Assessment — Initial Findings (Orders, Order Items, Payments)

## 1. Purpose

The purpose of source data profiling is to evaluate the structure, quality, and relational integrity of the Olist datasets before warehouse ingestion. This assessment identifies candidate primary keys, potential relationships, missing values, and transformation requirements that will inform the warehouse architecture and dimensional model.

## 2. Source Dataset Overview

| Dataset | Record count | Candidate primary key | Grain |
|---|---:|---|---|
| Orders | 99,441 | `order_id` | One row per order |
| Order Items | 112,650 | `order_id` + `order_item_id` | One row per order item |
| Order Payments | 103,886 | `order_id` + `payment_sequential` | One row per payment sequence |
| Customers | 99,441 | `customer_id` | One row per order-associated customer record `customer_id` |
| Products | 32,951 | `product_id` | One row per product |

## 3. Primary Key Validation

Candidate primary keys were evaluated for uniqueness and completeness using pandas. The Orders dataset was evaluated using `order_id`, while Order Items and Order Payments were evaluated using the composite keys (`order_id`, `order_item_id`) and (`order_id`, `payment_sequential`), respectively. Likewise, Customers and Products datasets were assessed using `customer_id` and `product_id`. All five candidate keys had zero duplicates and zero missing key values in the current source extracts..

| Dataset | Duplicate candidate keys | Missing key values |
|---|---:|---:|
| Orders | 0 | 0 |
| Order Items | 0 | 0 |
| Payments | 0 | 0 |
| Customers | 0 | 0 |
| Products | 0 | 0 |

## 4. Referential Integrity Findings

Referential integrity was assessed using full outer joins on the relevant relationship keys, with `indicator=True` to distinguish matched and unmatched records. Orders was the left dataset for the Orders–Order Items, Orders–Payments, and Orders–Customers relationships. Order Items was the left dataset for the Order Items–Products relationship`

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

### Orders and Customers

| Join result | Rows | Interpretation |
|---|---:|---:|
| both | 99,441 | Customer records successfully matched |
| left_only | 0 | No orders without matching customer records |
| right_only | 0 | 	No customer records without matching orders |

### Order Items and Products

| Join result | Rows | Interpretation |
|---|---:|---:|
| both | 112,650 | Order Items records successfully matched |
| left_only | 0 | No order items referencing nonexistent products |
| right_only | 0 | No products without matching order items |

## 5. Data Quality Observations

Within the unmatched records of Order-Order items, I noticed the `order_status` were unavailable (603), canceled (164), created (5), invoiced (2), shipped (1). This was interesting, as it revealed 8 orders that were ether created, invoiced, or shipped. This could imply something operational or reflect incomplete historical extract and would need further evaluation, so will be kept for additional analyses.

Likewise, regarding the 1 unmatched record with Orders-Order Payment, extracting that record in the outer join revealed a delivered order without a corresponding payment record. When pulling said record up in the Order Items by `order_id`, it appears there are three order-item records associated with a single delivered order, each carrying `price`, `freight_value`, and `shipping_limit_date` totaling in R$134.97 in item prices and R$8.49 in freight. This will be kept as well for potential operational process analyses.

Regarding Order-Customers, I uncovered it has a one-to-one relationship. An important finding was the role of   `customer_unique_id`, as evaluation showed 2,997 customer identities (`customer_unique_id`) had multiple customer records. One  identity having a max of 17 customer records.

When exploring Order Items-Products, separately, Products showed 610 records missing all four descriptive attributes (`product_category_name`, `product_name_lenght`, `product_description_lenght`, `product_photos_qty`), while 2 records were missing all four physical measurement attributions (`product_weight_g`, `product_length_cm`, `product_height_cm`,`product_width_cm`). Overlapping groups showed 1 product missing from both. All 112,650 Order Items matched products. All 32,951 products appear in at least one order-item record. Maximum of 467 distinct orders per product and 527 order-item records per product.

## 6. Proposed Warehouse Design Implications

**Bronze Layer** (Preserve Raw Anomalies)

* Load all 99,441 Orders, 112,650 Order Items, 103,886 Order Payments, 99,441 Cutomers, and 32,951 Products without filtering out edge cases.
* Keep the 775 orders without items and the 1 delivered order without payment intact to support operational investigations and full lineage.
* Add ingestion metadata of source filename, ingestion timestamp, and batch indentfier.

**Silver Layer** (Enforce Integrity & Flag Edge Cases)

* Implement explicit data quality checks for uniqueness on `order_id` (Orders), `order_id` + `order_item_id` (Items), `order_id` + `payment_sequential` (Payments), `customer_id` and `customer_unique_id` (Customers), and `product_id` (Products).
* Preserve all source orders in the Silver layer, validate their relationships with order items and payments, and generate flags identifying missing related records
* Keep Order Items at the line-item grain and Order Payments at proposed grain to prevent fan-out duplication before aggregation.
* Keep `customer_id` and `customer_unique_id` to support order-level relationships and distinct-customer analysis
* Preserve products with incomplete metadata and record data quality indicators for missing descriptive and physical attributes.

**Gold Layer** (Business-Ready Modeling)

| Gold fact table | Grain |
|---|---|
| `fact_orders` | One row per order |
| `fact_order_items` | One row per order item |
| `fact_payments` | One row per payment sequence |

* Model fact_order_items, include fact_orders, and fact_payments separately to avoid double counting the R$134.97 item total across multiple payment rows.
* Define metric-specific inclusion rules for executive reporting. Completed-sales metrics may exclude canceled and unavailable orders, while operational dashboards should retain them for cancellation, availability, and fulfillment analysis. Flagged anomalies should remain accessible through an Operational Exceptions mart.

## 7. Outstanding Questions

1. How should `customer_id` and `customer_unique_id` be represented in the Gold customer dimension to support accurate distinct-customer and repeat-purchase metrics?
2. Are the eight created, invoiced, or shipped orders without items genuine operational exceptions or incomplete source records?
3. How should we distinguish recorded order value from recorded payment revenue?
4. How should payment installments and multiple payment sequences affect financial metrics?
5. Do Customers and Products contain missing or orphaned relationships?
6. Which operational statuses should qualify for each executive KPI?
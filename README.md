# Olist E-Commerce Data Warehouse

An end-to-end data engineering and analytics project built with **Databricks, SQL, Delta Lake, and Power BI**.

## Project Overview

This project transforms raw Brazilian e-commerce data into a structured analytical data warehouse. It demonstrates how raw source files can be ingested, standardized, validated, reconciled, and modeled to support business intelligence and operational analysis.

The warehouse follows a **medallion architecture**, separating raw ingestion, data refinement, and analytical modeling into distinct layers.

## Architecture

```mermaid
flowchart TD
    A["Olist Source CSV Files"] --> B["Landing<br/>Unity Catalog Volume"]
    B --> C["Bronze<br/>Raw Ingestion"]
    C --> D["Silver<br/>Standardization & Quality"]
    D --> E["Gold<br/>Dimensional Models"]
    E --> F["Power BI<br/>Planned Reporting"]

    C --- C1["COPY INTO<br/>Ingestion Metadata"]
    D --- D1["Type Conversion<br/>Quality Flags<br/>Cross-table Reconciliation"]
    E --- E1["Fact Tables<br/>Dimension Tables<br/>Business Measures"]
```

**Platform:** Databricks Free Edition  
**Storage:** Delta Lake  
**Catalog:** Unity Catalog  
**Language:** SQL  
**BI:** Power BI

## Data Sources

The project uses five datasets from the Olist Brazilian E-Commerce dataset:

| Dataset | Records | Grain |
|---|---:|---|
| Orders | 99,441 | One row per order |
| Order Items | 112,650 | One row per order item |
| Payments | 103,886 | One row per payment sequence |
| Customers | 99,441 | One row per customer record |
| Products | 32,951 | One row per product |

**Total: 448,369 source records across five datasets.**

## Data Warehouse Design

The warehouse uses a single Unity Catalog with separate schemas for each architectural layer:

- `landing` — source CSV files stored in a managed volume.
- `bronze` — append-oriented raw ingestion with source and ingestion metadata.
- `silver` — standardized, typed, and quality-checked datasets.
- `gold` — dimensional analytical tables designed for reporting.

### Bronze

- Ingested all five source datasets using Databricks `COPY INTO`.
- Retained raw source attributes as strings.
- Added ingestion metadata, including source file, ingestion timestamp, and batch identifier.
- Validated source record counts and candidate keys.
- Tested rerun behavior to confirm previously ingested files were not duplicated.

### Silver

- Converted source fields into appropriate data types using `TRY_CAST`.
- Standardized column names and retained relevant ingestion metadata.
- Implemented data-quality flags for lifecycle timestamp inconsistencies, invalid numeric values, and missing product attributes.
- Preserved source anomalies rather than silently correcting or discarding them.
- Reconciled relationships between orders, items, payments, customers, and products.

### Gold

Five dimensional analytical tables have been implemented:

| Table | Grain | Purpose |
|---|---|---|
| `fact_orders` | One row per order | Order lifecycle and delivery performance |
| `fact_order_items` | One row per order item | Product, seller, price, and freight analysis |
| `fact_payments` | One row per payment sequence | Payment methods, installments, and payment values |
| `dim_customers` | One row per customer record | Customer identity and geographic attributes |
| `dim_products` | One row per product | Product attributes and quality indicators |

Surrogate keys are generated using deterministic SHA-256 hashes.

The fact tables retain their distinct grains to avoid incorrect aggregations when analyzing orders, items, and payments together.

## Data Quality and Validation

Validation has been performed across all three warehouse layers.

### Validation Results

| Validation | Result |
|---|---:|
| Bronze source records ingested | 448,369 |
| Silver-to-Bronze row-count discrepancies | 0 |
| Gold-to-Silver row-count discrepancies | 0 |
| Unmatched order-item product keys | 0 |
| Unmatched order customer keys | 0 |
| Unmatched payment order keys | 0 |
| Unmatched order-item order keys | 0 |
| Inconsistent delivery calendar-day calculations | 0 |
| Inconsistent delivery duration calculations | 0 |

### Financial Reconciliation

Order items and payments were independently aggregated at order level to avoid many-to-many join fanout.

Among orders containing both item and payment records:

- 98,665 orders were eligible for comparison.
- 98,089 had exact item-plus-freight and payment-value matches.
- 576 had monetary discrepancies.
- Exact matches represented approximately 99.42% of the eligible orders.

The source amounts were preserved through Silver and Gold. Discrepancies were identified and retained for analysis rather than silently adjusted.

### Delivery Performance

Delivery performance was calculated using calendar-day differences between actual and estimated delivery dates.

| Delivery Classification | Orders |
|---|---:|
| Early | 88,649 |
| On time | 1,292 |
| Late | 6,535 |
| Missing actual delivery date | 2,965 |

The delivery classification excludes orders without an actual customer delivery timestamp.

## Current Status

- [x] Source data profiling
- [x] Warehouse architecture and design decisions
- [x] Bronze ingestion
- [x] Silver transformations and quality checks
- [x] Gold dimensional modeling
- [x] Gold validation and reconciliation
- [X] Power BI data model and measures
- [X] Business intelligence dashboards
- [X] Business findings and recommendations

## Planned Business Analysis

The reporting layer will explore:

- Order volume and delivery performance.
- Product category and seller performance.
- Customer geography and repeat purchasing.
- Payment methods and installment behavior.
- Differences between item value, freight, and observed payment totals.

## Project Objective

The goal is to demonstrate the complete analytical workflow: engineering a reliable data foundation, defining meaningful business measures, and translating validated data into insights that support business decisions.

## Power BI Analytics

An interactive Power BI report was developed using the Gold-layer dimensional model in Databricks. The report contains three pages designed to explore order performance, product and seller performance, and customer and payment behavior.

### Report Pages

**1. Executive Overview**
- Total order volume and monthly trends.
- Merchandise value, freight, and observed payment value.
- Delivery outcomes and average delivery duration.
- Interactive purchase date and order status filters.

**2. Product & Seller Performance**
- Top 10 product categories by merchandise value.
- Top 10 sellers by merchandise value.
- Merchandise value compared with freight by product category.
- Product category and seller filters.

**3. Customer & Payment Analysis**
- Customer records by state.
- Unique, repeat, and one-time customer metrics.
- Payment transactions by payment method.
- Payment value by method and installment count.

### Key Metrics

| Metric | Result |
|---|---:|
| Total Orders | 99,441 |
| Unique Customers | 96,096 |
| Products | 32,951 |
| Merchandise Value | R$13,591,643.70 |
| Freight Value | R$2,251,909.54 |
| Observed Payment Value | R$16,008,872.12 |
| Average Delivery Duration | 12.56 days |
| Late Delivery Rate | 6.77% |

*Payment value represents recorded payment transactions and is not treated as recognized revenue.*

### Report File

The Power BI Desktop report is available here:

[`powerbi/Olist_Ecommerce_Analytics.pbix`](powerbi/Olist_Ecommerce_Analytics.pbix)

### Screenshots

Report screenshots demonstrate the three report pages

![Executive Overview](docs/images/executive-overview.png)

![Product & Seller Performance](docs/images/product-seller-performance.png)

![Customer & Payment Analysis](docs/images/customer-payment-analysis.png)
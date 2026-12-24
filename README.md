# Olist E-Commerce Data Warehouse

An end-to-end data engineering and analytics project built with **Databricks, SQL, Delta Lake, and Power BI**.

## Project Overview

This project transforms raw Brazilian e-commerce data into a structured analytical data warehouse. It demonstrates how raw source files can be ingested, standardized, validated, reconciled, and modeled to support business intelligence and operational analysis.

The warehouse follows a **medallion architecture**, separating raw ingestion, data refinement, and analytical modeling into distinct layers.

## Architecture

```text
Source CSV Files
      |
      v
   Landing
      |
      v
   Bronze
  Raw ingestion
  COPY INTO
      |
      v
   Silver
  Standardization
  Type conversion
  Quality flags
      |
      v
    Gold
  Dimensional models
      |
      v
   Power BI
  Planned reporting layer
```

**Platform:** Databricks Free Edition  
**Storage:** Delta Lake  
**Language:** SQL  
**BI:** Power BI (planned)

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

Examples include:

- Source-to-Bronze and Bronze-to-Silver record-count reconciliation.
- Primary and composite key uniqueness checks.
- Foreign-key coverage and orphan-record checks.
- Numeric conversion and business-rule validation.
- Cross-table financial reconciliation between order items and payments.
- Delivery duration and calendar-day delay verification.
- Gold-to-Silver aggregation reconciliation.

The project also preserves and documents unusual source conditions, including orders without associated item or payment records and products with missing descriptive attributes.

## Current Status

- [x] Source data profiling
- [x] Warehouse architecture and design decisions
- [x] Bronze ingestion
- [x] Silver transformations and quality checks
- [x] Gold dimensional modeling
- [x] Gold validation and reconciliation
- [ ] Power BI data model and measures
- [ ] Business intelligence dashboards
- [ ] Business findings and recommendations

## Planned Business Analysis

The reporting layer will explore:

- Order volume and delivery performance.
- Product category and seller performance.
- Customer geography and repeat purchasing.
- Payment methods and installment behavior.
- Differences between item value, freight, and observed payment totals.

## Project Objective

The goal is to demonstrate the complete analytical workflow: engineering a reliable data foundation, defining meaningful business measures, and translating validated data into insights that support business decisions.

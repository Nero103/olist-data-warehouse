CREATE SCHEMA IF NOT EXISTS olist_warehouse.silver
COMMENT 'Cleansed, standardized, and reconciled Olist data, including validated business entities and data-quality indicators.';

DESCRIBE SCHEMA EXTENDED olist_warehouse.silver;

CREATE TABLE IF NOT EXISTS olist_warehouse.silver.orders (
    order_id STRING,
    customer_id STRING,
    order_status STRING,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    missing_lifecycle_timestamp_flag BOOLEAN,
    carrier_before_purchase_flag BOOLEAN,
    delivery_before_carrier_flag BOOLEAN,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING
) USING DELTA
COMMENT 'Cleansed and standardized Olist order records with lifecycle data-quality flags and ingestion metadata.';

DESCRIBE TABLE EXTENDED olist_warehouse.silver.orders;
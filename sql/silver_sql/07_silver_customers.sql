CREATE TABLE IF NOT EXISTS olist_warehouse.silver.customers (
    customer_id STRING,
    customer_unique_id STRING,
    customer_zip_code_prefix STRING,
    customer_city STRING,
    customer_state STRING,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING
) USING DELTA;
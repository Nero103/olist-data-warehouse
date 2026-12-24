INSERT INTO olist_warehouse.silver.customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
)
WITH casted_customers AS (
    SELECT customer_id,
        customer_unique_id,
        customer_zip_code_prefix,
        TRIM(customer_city) AS customer_city,
        UPPER(TRIM(customer_state)) AS customer_state,
        source_file,
        source_file_modified_at,
        ingested_at,
        ingestion_batch_id
    FROM olist_warehouse.bronze.customers
)
SELECT customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM casted_customers;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customer_identities
FROM olist_warehouse.silver.customers;
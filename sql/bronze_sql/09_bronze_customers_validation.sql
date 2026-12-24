COPY INTO olist_warehouse.bronze.customers
FROM (
    SELECT
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix,
        customer_city,
        customer_state,
        _metadata.file_path AS source_file,
        _metadata.file_modification_time
            AS source_file_modified_at,
        current_timestamp() AS ingested_at,
        'olist_customers_initial_001' AS ingestion_batch_id,
        CAST(NULL AS STRING) AS _rescued_data
    FROM '/Volumes/olist_warehouse/landing/source_files/customers/'
)
FILEFORMAT = CSV
VALIDATE ALL
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(source_file) AS rows_with_source,
    COUNT(ingested_at) AS rows_with_ingestion_time,
    COUNT(ingestion_batch_id) AS rows_with_batch_id
FROM olist_warehouse.bronze.customers;
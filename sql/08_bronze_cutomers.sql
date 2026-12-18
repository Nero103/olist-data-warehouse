CREATE TABLE IF NOT EXISTS olist_warehouse.bronze.customers (
    customer_id STRING,
    customer_unique_id STRING,
    customer_zip_code_prefix STRING,
    customer_city STRING,
    customer_state STRING,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING,
    _rescued_data STRING
)
USING DELTA;

SELECT *
FROM read_files(
    '/Volumes/olist_warehouse/landing/source_files/customers/',
    format => 'csv',
    header => true,
    inferSchema => False
)
LIMIT 10;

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
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);
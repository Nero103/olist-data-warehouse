CREATE TABLE IF NOT EXISTS olist_warehouse.bronze.payments (
    order_id STRING,
    payment_sequential STRING,
    payment_type STRING,
    payment_installments STRING,
    payment_value STRING,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING,
    _rescued_data STRING
)
USING DELTA;

SELECT *
FROM read_files(
    '/Volumes/olist_warehouse/landing/source_files/payments/',
    format => 'csv',
    header => true,
    inferSchema => false
)
LIMIT 10;

COPY INTO olist_warehouse.bronze.payments
FROM (
    SELECT
        order_id,
        payment_sequential,
        payment_type,
        payment_installments,
        payment_value,
        _metadata.file_path AS source_file,
        _metadata.file_modification_time
            AS source_file_modified_at,
        current_timestamp() AS ingested_at,
        'olist_payments_initial_001' AS ingestion_batch_id,
        CAST(NULL AS STRING) AS _rescued_data
    FROM '/Volumes/olist_warehouse/landing/source_files/payments/'
)
FILEFORMAT = CSV
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);
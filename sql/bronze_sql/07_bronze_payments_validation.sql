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
VALIDATE ALL
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, payment_sequential) AS unique_payment_records,
    COUNT(source_file) AS rows_with_source,
    COUNT(ingested_at) AS rows_with_ingestion_time,
    COUNT(ingestion_batch_id) AS rows_with_batch_id
FROM olist_warehouse.bronze.payments;
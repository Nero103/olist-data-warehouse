-- Verify first load
COPY INTO olist_warehouse.bronze.orders
FROM (
    SELECT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp,
        order_approved_at,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        order_delivered_carrier_date,
        _metadata.file_path AS source_file,
        _metadata.file_modification_time
            AS source_file_modified_at,
        current_timestamp() AS ingested_at,
        'olist_initial_001' AS ingestion_batch_id,
        CAST(NULL AS STRING) AS _rescued_data
    FROM '/Volumes/olist_warehouse/landing/source_files/orders/'
)
FILEFORMAT = CSV
VALIDATE ALL
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);

-- Validate population
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(source_file) AS rows_with_source,
    COUNT(ingested_at) AS rows_with_ingestion_time,
    COUNT(ingestion_batch_id) AS rows_with_batch_id
FROM olist_warehouse.bronze.orders;


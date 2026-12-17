COPY INTO olist_warehouse.bronze.order_items
FROM (
    SELECT
        order_id,
        order_item_id,
        product_id,
        seller_id,
        shipping_limit_date,
        price,
        freight_value,
        _metadata.file_path AS source_file,
        _metadata.file_modification_time
            AS source_file_modified_at,
        current_timestamp() AS ingested_at,
        'olist_items_initial_001' AS ingestion_batch_id,
        CAST(NULL AS STRING) AS _rescued_data
    FROM '/Volumes/olist_warehouse/landing/source_files/order_items/'
)
FILEFORMAT = CSV
VALIDATE ALL
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, order_item_id) AS unique_order_items,
    COUNT(source_file) AS rows_with_source,
    COUNT(ingested_at) AS rows_with_ingestion_time,
    COUNT(ingestion_batch_id) AS rows_with_batch_id
FROM olist_warehouse.bronze.order_items;
CREATE TABLE IF NOT EXISTS olist_warehouse.bronze.order_items(
    order_id STRING,
    order_item_id STRING,
    product_id STRING,
    seller_id STRING,
    shipping_limit_date STRING,
    price STRING,
    freight_value STRING,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING,
    _rescued_data STRING
)
USING DELTA;

-- Inspect file metadata

SELECT
    order_id,
    order_item_id,
    _metadata.file_path AS source_file,
    _metadata.file_modification_time AS source_file_modified_at
FROM read_files(
    '/Volumes/olist_warehouse/landing/source_files/order_items/',
    format => 'csv',
    header => true,
    inferSchema => false
)
LIMIT 10;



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
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);
CREATE TABLE IF NOT EXISTS olist_warehouse.bronze.orders (
    order_id STRING,
    customer_id STRING,
    order_status STRING,
    order_purchase_timestamp STRING,
    order_approved_at STRING,
    order_delivered_customer_date STRING,
    order_estimated_delivery_date STRING,
    order_delivered_carrier_date STRING,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING,
    _rescued_data STRING
)
USING DELTA;

-- Verify bronze table
DESCRIBE TABLE olist_warehouse.bronze.orders;

SELECT COUNT(*)
FROM olist_warehouse.bronze.orders;

-- Prepare the first load

-- Inspect file metadata

SELECT
    order_id,
    order_status,
    _metadata.file_path AS source_file,
    _metadata.file_modification_time AS source_file_modified_at
FROM read_files(
    '/Volumes/olist_warehouse/landing/source_files/orders/',
    format => 'csv',
    header => true,
    inferSchema => false
)
LIMIT 5;


-- Initiate the first Bronze load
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
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);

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
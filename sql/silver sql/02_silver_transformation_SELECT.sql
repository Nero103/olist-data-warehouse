WITH casted_orders AS (
SELECT order_id,
    customer_id,
    TRIM(order_status) AS order_status,
    TRY_CAST(order_purchase_timestamp AS TIMESTAMP) AS order_purchase_timestamp,
    TRY_CAST(order_approved_at AS TIMESTAMP) AS order_approved_at,
    TRY_CAST(order_delivered_carrier_date AS TIMESTAMP) AS order_delivered_carrier_date,
    TRY_CAST(order_delivered_customer_date AS TIMESTAMP) AS order_delivered_customer_date,
    TRY_CAST(order_estimated_delivery_date AS TIMESTAMP) AS order_estimated_delivery_date,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM olist_warehouse.bronze.orders
)
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids,

    SUM(CASE WHEN missing_lifecycle_timestamp_flag
        THEN 1 ELSE 0 END) AS missing_lifecycle_flags,

    SUM(CASE WHEN carrier_before_purchase_flag
        THEN 1 ELSE 0 END) AS carrier_before_purchase_flags,

    SUM(CASE WHEN delivery_before_carrier_flag
        THEN 1 ELSE 0 END) AS delivery_before_carrier_flags,

    SUM(CASE WHEN missing_lifecycle_timestamp_flag IS NULL
        THEN 1 ELSE 0 END) AS null_lifecycle_flags,

    SUM(CASE WHEN carrier_before_purchase_flag IS NULL
        THEN 1 ELSE 0 END) AS null_carrier_flags,

    SUM(CASE WHEN delivery_before_carrier_flag IS NULL
        THEN 1 ELSE 0 END) AS null_delivery_flags
FROM (
    SELECT order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    CASE WHEN order_status = 'delivered'
        AND (order_approved_at IS NULL
            OR order_delivered_customer_date IS NULL
            OR order_delivered_carrier_date IS NULL)
        THEN TRUE
        ELSE FALSE
        END AS missing_lifecycle_timestamp_flag,
    CASE WHEN order_delivered_carrier_date IS NOT NULL 
        AND order_purchase_timestamp IS NOT NULL 
        AND order_delivered_carrier_date < order_purchase_timestamp
        THEN TRUE
        ELSE FALSE
        END AS carrier_before_purchase_flag,
    CASE WHEN order_delivered_customer_date IS NOT NULL 
        AND order_delivered_carrier_date IS NOT NULL 
        AND order_delivered_customer_date < order_delivered_carrier_date
        THEN TRUE 
        ELSE FALSE 
        END AS delivery_before_carrier_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM casted_orders
) AS transformed_orders;

-- Load data into Silver
INSERT INTO olist_warehouse.silver.orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    missing_lifecycle_timestamp_flag,
    carrier_before_purchase_flag,
    delivery_before_carrier_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
)
WITH casted_orders AS (
SELECT order_id,
    customer_id,
    TRIM(order_status) AS order_status,
    TRY_CAST(order_purchase_timestamp AS TIMESTAMP) AS order_purchase_timestamp,
    TRY_CAST(order_approved_at AS TIMESTAMP) AS order_approved_at,
    TRY_CAST(order_delivered_carrier_date AS TIMESTAMP) AS order_delivered_carrier_date,
    TRY_CAST(order_delivered_customer_date AS TIMESTAMP) AS order_delivered_customer_date,
    TRY_CAST(order_estimated_delivery_date AS TIMESTAMP) AS order_estimated_delivery_date,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM olist_warehouse.bronze.orders
)
SELECT order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    CASE WHEN order_status = 'delivered'
        AND (order_approved_at IS NULL
            OR order_delivered_customer_date IS NULL
            OR order_delivered_carrier_date IS NULL)
        THEN TRUE
        ELSE FALSE
        END AS missing_lifecycle_timestamp_flag,
    CASE WHEN order_delivered_carrier_date IS NOT NULL 
        AND order_purchase_timestamp IS NOT NULL 
        AND order_delivered_carrier_date < order_purchase_timestamp
        THEN TRUE
        ELSE FALSE
        END AS carrier_before_purchase_flag,
    CASE WHEN order_delivered_customer_date IS NOT NULL 
        AND order_delivered_carrier_date IS NOT NULL 
        AND order_delivered_customer_date < order_delivered_carrier_date
        THEN TRUE 
        ELSE FALSE 
        END AS delivery_before_carrier_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM casted_orders;

SELECT COUNT(*) AS total_rows
FROM olist_warehouse.silver.orders;

-- Validation
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    SUM(CASE WHEN missing_lifecycle_timestamp_flag THEN 1 ELSE 0 END) AS missing_lifecycle_flags,
    SUM(CASE WHEN carrier_before_purchase_flag THEN 1 ELSE 0 END) AS carrier_before_purchase_flags,
    SUM(CASE WHEN delivery_before_carrier_flag THEN 1 ELSE 0 END) AS delivery_before_carrier_flags
FROM olist_warehouse.silver.orders;
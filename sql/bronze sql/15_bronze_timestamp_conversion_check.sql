-- Run each query one at a time

-- Order Purchase Timestamp
With bronze_ts AS (
    SELECT order_purchase_timestamp AS raw_timestamp,
    TRY_CAST(NULLIF(TRIM(order_purchase_timestamp), '') AS TIMESTAMP) AS parsed_timestamp
    FROM olist_warehouse.bronze.orders
)
SELECT COUNT(*) AS total_rows,
    COUNT_IF(raw_timestamp IS NULL) AS null_values,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) = '') AS blank_values,
    COUNT(parsed_timestamp) AS valid_timestamps,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) <> '' AND parsed_timestamp IS NULL) AS malformed_values,
    MIN(parsed_timestamp) AS earliest_timestamp,
    MAX(parsed_timestamp) AS latest_timestamp
FROM bronze_ts;

-- Order Approved At
With bronze_ts AS (
    SELECT order_approved_at AS raw_timestamp,
    TRY_CAST(NULLIF(TRIM(order_approved_at), '') AS TIMESTAMP) AS parsed_timestamp
    FROM olist_warehouse.bronze.orders
)
SELECT COUNT(*) AS total_rows,
    COUNT_IF(raw_timestamp IS NULL) AS null_values,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) = '') AS blank_values,
    COUNT(parsed_timestamp) AS valid_timestamps,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) <> '' AND parsed_timestamp IS NULL) AS malformed_values,
    MIN(parsed_timestamp) AS earliest_timestamp,
    MAX(parsed_timestamp) AS latest_timestamp
FROM bronze_ts;

-- Order Delivered Carrier Date
With bronze_ts AS (
    SELECT order_delivered_carrier_date AS raw_timestamp,
    TRY_CAST(NULLIF(TRIM(order_delivered_carrier_date), '') AS TIMESTAMP) AS parsed_timestamp
    FROM olist_warehouse.bronze.orders
)
SELECT COUNT(*) AS total_rows,
    COUNT_IF(raw_timestamp IS NULL) AS null_values,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) = '') AS blank_values,
    COUNT(parsed_timestamp) AS valid_timestamps,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) <> '' AND parsed_timestamp IS NULL) AS malformed_values,
    MIN(parsed_timestamp) AS earliest_timestamp,
    MAX(parsed_timestamp) AS latest_timestamp
FROM bronze_ts;

-- Order Customer Carrier Date
With bronze_ts AS (
    SELECT order_delivered_customer_date AS raw_timestamp,
    TRY_CAST(NULLIF(TRIM(order_delivered_customer_date), '') AS TIMESTAMP) AS parsed_timestamp
    FROM olist_warehouse.bronze.orders
)
SELECT COUNT(*) AS total_rows,
    COUNT_IF(raw_timestamp IS NULL) AS null_values,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) = '') AS blank_values,
    COUNT(parsed_timestamp) AS valid_timestamps,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) <> '' AND parsed_timestamp IS NULL) AS malformed_values,
    MIN(parsed_timestamp) AS earliest_timestamp,
    MAX(parsed_timestamp) AS latest_timestamp
FROM bronze_ts;

-- Order Estimated Delivery Date
With bronze_ts AS (
    SELECT order_estimated_delivery_date AS raw_timestamp,
    TRY_CAST(NULLIF(TRIM(order_estimated_delivery_date), '') AS TIMESTAMP) AS parsed_timestamp
    FROM olist_warehouse.bronze.orders
)
SELECT COUNT(*) AS total_rows,
    COUNT_IF(raw_timestamp IS NULL) AS null_values,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) = '') AS blank_values,
    COUNT(parsed_timestamp) AS valid_timestamps,
    COUNT_IF(raw_timestamp IS NOT NULL AND TRIM(raw_timestamp) <> '' AND parsed_timestamp IS NULL) AS malformed_values,
    MIN(parsed_timestamp) AS earliest_timestamp,
    MAX(parsed_timestamp) AS latest_timestamp
FROM bronze_ts;
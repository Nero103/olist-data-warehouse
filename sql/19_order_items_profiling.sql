-- Order Item Profiling
WITH base AS (
    SELECT
        order_item_id AS raw_order_item_id,
        TRY_CAST(NULLIF(TRIM(order_item_id), '') AS INT) AS val_order_item_id,

        price AS raw_price,
        TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2)) AS val_price,

        freight_value AS raw_freight_value,
        TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2)) AS val_freight_value
    FROM olist_warehouse.bronze.order_items
)
SELECT
    'order_item_id' AS column_name,
    'INT' AS target_type,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE raw_order_item_id IS NULL) AS null_count,
    COUNT(*) FILTER (WHERE raw_order_item_id IS NOT NULL AND TRIM(raw_order_item_id) = '') AS blank_count,
    COUNT(*) FILTER (WHERE val_order_item_id IS NOT NULL) AS valid_conversions,
    COUNT(*) FILTER (
        WHERE raw_order_item_id IS NOT NULL
          AND TRIM(raw_order_item_id) <> ''
          AND val_order_item_id IS NULL
    ) AS malformed_count,
    MIN(val_order_item_id) AS min_valid,
    MAX(val_order_item_id) AS max_valid
FROM base

UNION ALL

SELECT
    'price' AS column_name,
    'DECIMAL(10,2)' AS target_type,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE raw_price IS NULL) AS null_count,
    COUNT(*) FILTER (WHERE raw_price IS NOT NULL AND TRIM(raw_price) = '') AS blank_count,
    COUNT(*) FILTER (WHERE val_price IS NOT NULL) AS valid_conversions,
    COUNT(*) FILTER (
        WHERE raw_price IS NOT NULL
          AND TRIM(raw_price) <> ''
          AND val_price IS NULL
    ) AS malformed_count,
    MIN(val_price) AS min_valid,
    MAX(val_price) AS max_valid
FROM base

UNION ALL

SELECT
    'freight_value' AS column_name,
    'DECIMAL(10,2)' AS target_type,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE raw_freight_value IS NULL) AS null_count,
    COUNT(*) FILTER (WHERE raw_freight_value IS NOT NULL AND TRIM(raw_freight_value) = '') AS blank_count,
    COUNT(*) FILTER (WHERE val_freight_value IS NOT NULL) AS valid_conversions,
    COUNT(*) FILTER (
        WHERE raw_freight_value IS NOT NULL
          AND TRIM(raw_freight_value) <> ''
          AND val_freight_value IS NULL
    ) AS malformed_count,
    MIN(val_freight_value) AS min_valid,
    MAX(val_freight_value) AS max_valid
FROM base;

-- Counts and Zero-Freight Check
WITH parsed_items AS (
    SELECT
        order_id,
        order_item_id AS raw_order_item_id,
        price AS raw_price,
        freight_value AS raw_freight_value,
        TRY_CAST(NULLIF(TRIM(order_item_id), '') AS INT) AS val_order_item_id,
        TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2)) AS val_price,
        TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2)) AS val_freight_value
    FROM olist_warehouse.bronze.order_items
)
SELECT
    'order_item_id <= 0' AS rule_name,
    'violation' AS finding_type,
    COUNT(*) AS exception_count,
    COUNT(*) FILTER (WHERE val_order_item_id IS NOT NULL) AS evaluated_converted_rows
FROM parsed_items
WHERE val_order_item_id IS NOT NULL
  AND val_order_item_id <= 0

UNION ALL

SELECT
    'price = 0' AS rule_name,
    'violation' AS finding_type,
    COUNT(*) AS exception_count,
    COUNT(*) FILTER (WHERE val_price IS NOT NULL) AS evaluated_converted_rows
FROM parsed_items
WHERE val_price IS NOT NULL
  AND val_price = 0

UNION ALL

SELECT
    'price < 0' AS rule_name,
    'violation' AS finding_type,
    COUNT(*) AS exception_count,
    COUNT(*) FILTER (WHERE val_price IS NOT NULL) AS evaluated_converted_rows
FROM parsed_items
WHERE val_price IS NOT NULL
  AND val_price < 0

UNION ALL

SELECT
    'freight_value < 0' AS rule_name,
    'violation' AS finding_type,
    COUNT(*) AS exception_count,
    COUNT(*) FILTER (WHERE val_freight_value IS NOT NULL) AS evaluated_converted_rows
FROM parsed_items
WHERE val_freight_value IS NOT NULL
  AND val_freight_value < 0

UNION ALL

SELECT
    'freight_value = 0' AS rule_name,
    'informational_count' AS finding_type,
    COUNT(*) AS exception_count,
    COUNT(*) FILTER (WHERE val_freight_value IS NOT NULL) AS evaluated_converted_rows
FROM parsed_items
WHERE val_freight_value IS NOT NULL
  AND val_freight_value = 0;

-- Shipping limit Timestamp readiness
WITH parsed_shipping AS (
    SELECT
        shipping_limit_date AS raw_shipping_limit_date,
        TRY_CAST(NULLIF(TRIM(shipping_limit_date), '') AS TIMESTAMP) AS shipping_limit_ts
    FROM olist_warehouse.bronze.order_items
)
SELECT
    'shipping_limit_date' AS column_name,
    'TIMESTAMP' AS target_type,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE raw_shipping_limit_date IS NULL) AS null_count,
    COUNT(*) FILTER (WHERE raw_shipping_limit_date IS NOT NULL AND TRIM(raw_shipping_limit_date) = '') AS blank_count,
    COUNT(*) FILTER (WHERE shipping_limit_ts IS NOT NULL) AS valid_conversions,
    COUNT(*) FILTER (
        WHERE raw_shipping_limit_date IS NOT NULL
          AND TRIM(raw_shipping_limit_date) <> ''
          AND shipping_limit_ts IS NULL
    ) AS malformed_count,
    MIN(shipping_limit_ts) AS earliest_timestamp,
    MAX(shipping_limit_ts) AS latest_timestamp
FROM parsed_shipping;

-- Shipping Limit Chronology
WITH joined_items AS (
    SELECT
        oi.order_id,
        oi.shipping_limit_date AS raw_shipping_limit_date,
        o.order_purchase_timestamp AS raw_order_purchase_timestamp,
        o.order_id AS matched_order_id,
        TRY_CAST(NULLIF(TRIM(oi.shipping_limit_date), '') AS TIMESTAMP) AS shipping_limit_ts,
        TRY_CAST(NULLIF(TRIM(o.order_purchase_timestamp), '') AS TIMESTAMP) AS purchase_ts
    FROM olist_warehouse.bronze.order_items AS oi
    LEFT JOIN olist_warehouse.bronze.orders AS o
        ON oi.order_id = o.order_id
)
SELECT
    COUNT(*) AS total_item_rows,
    COUNT(*) FILTER (WHERE matched_order_id IS NOT NULL) AS matched_order_rows,
    COUNT(*) FILTER (WHERE matched_order_id IS NULL) AS unmatched_order_rows,
    COUNT(*) FILTER (
        WHERE matched_order_id IS NOT NULL
          AND shipping_limit_ts IS NOT NULL
          AND purchase_ts IS NOT NULL
          AND shipping_limit_ts < purchase_ts
    ) AS shipping_before_purchase_rows,
    COUNT(*) FILTER (
        WHERE matched_order_id IS NOT NULL
          AND shipping_limit_ts IS NOT NULL
          AND purchase_ts IS NOT NULL
          AND shipping_limit_ts >= purchase_ts
    ) AS shipping_on_or_after_purchase_rows,
    COUNT(*) FILTER (
        WHERE matched_order_id IS NOT NULL
          AND (shipping_limit_ts IS NULL OR purchase_ts IS NULL)
    ) AS matched_with_null_or_unparseable_ts
FROM joined_items;
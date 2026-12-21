-- Product Profiling
WITH src AS (
    SELECT
        product_name_lenght AS product_name_lenght_raw,
        product_description_lenght AS product_description_lenght_raw,
        product_photos_qty AS product_photos_qty_raw,
        product_weight_g AS product_weight_g_raw,
        product_length_cm AS product_length_cm_raw,
        product_height_cm AS product_height_cm_raw,
        product_width_cm AS product_width_cm_raw
    FROM olist_warehouse.bronze.products
),
profiled AS (
    SELECT 'product_name_lenght' AS column_name, 'INT' AS expected_silver_type, product_name_lenght_raw AS raw_val,
    TRY_CAST(NULLIF(TRIM(product_name_lenght_raw), '') AS INT) AS converted_num FROM src
    UNION ALL
    SELECT 'product_description_lenght' AS column_name, 'INT' AS expected_silver_type, product_description_lenght_raw AS raw_val, TRY_CAST(NULLIF(TRIM(product_description_lenght_raw), '') AS INT) AS converted_num FROM src
    UNION ALL
    SELECT 'product_photos_qty' AS column_name, 'INT' AS expected_silver_type, product_photos_qty_raw AS raw_val, TRY_CAST(NULLIF(TRIM(product_photos_qty_raw), '') AS INT) AS converted_num FROM src
    UNION ALL
    SELECT 'product_weight_g' AS column_name, 'DECIMAL(10,2)' AS expected_silver_type, product_weight_g_raw AS raw_val, TRY_CAST(NULLIF(TRIM(product_weight_g_raw), '') AS DECIMAL(10,2)) AS converted_num FROM src
    UNION ALL
    SELECT 'product_length_cm' AS column_name, 'DECIMAL(10,2)' AS expected_silver_type, product_length_cm_raw AS raw_val, TRY_CAST(NULLIF(TRIM(product_length_cm_raw), '') AS DECIMAL(10,2)) AS converted_num FROM src
    UNION ALL
    SELECT 'product_height_cm' AS column_name, 'DECIMAL(10,2)' AS expected_silver_type, product_height_cm_raw AS raw_val, TRY_CAST(NULLIF(TRIM(product_height_cm_raw), '') AS DECIMAL(10,2)) AS converted_num FROM src
    UNION ALL
    SELECT 'product_width_cm' AS column_name, 'DECIMAL(10,2)' AS expected_silver_type, product_width_cm_raw AS raw_val, TRY_CAST(NULLIF(TRIM(product_width_cm_raw), '') AS DECIMAL(10,2)) AS converted_num FROM src
)
SELECT
    column_name,
    expected_silver_type,
    COUNT(*) AS total_rows,
    COUNT_IF(raw_val IS NULL) AS null_values,
    COUNT_IF(raw_val IS NOT NULL AND TRIM(raw_val) = '') AS blank_values,
    COUNT_IF(converted_num IS NOT NULL) AS valid_conversions,
    COUNT_IF(raw_val IS NOT NULL AND TRIM(raw_val) <> '' AND converted_num IS NULL) AS malformed_values,
    MIN(converted_num) AS min_converted_value,
    MAX(converted_num) AS max_converted_value
FROM profiled
GROUP BY column_name, expected_silver_type
ORDER BY column_name;

-- Investigate missing attribue paterns
WITH flagged AS (
    SELECT
        product_id,
        (
            NULLIF(TRIM(product_name_lenght), '') IS NULL
            AND NULLIF(TRIM(product_description_lenght), '') IS NULL
            AND NULLIF(TRIM(product_photos_qty), '') IS NULL
        ) AS desc_all_missing,
        (
            NULLIF(TRIM(product_name_lenght), '') IS NULL
            OR NULLIF(TRIM(product_description_lenght), '') IS NULL
            OR NULLIF(TRIM(product_photos_qty), '') IS NULL
        ) AS desc_any_missing,
        (
            NULLIF(TRIM(product_weight_g), '') IS NULL
            AND NULLIF(TRIM(product_length_cm), '') IS NULL
            AND NULLIF(TRIM(product_height_cm), '') IS NULL
            AND NULLIF(TRIM(product_width_cm), '') IS NULL
        ) AS phys_all_missing,
        (
            NULLIF(TRIM(product_weight_g), '') IS NULL
            OR NULLIF(TRIM(product_length_cm), '') IS NULL
            OR NULLIF(TRIM(product_height_cm), '') IS NULL
            OR NULLIF(TRIM(product_width_cm), '') IS NULL
        ) AS phys_any_missing
    FROM olist_warehouse.bronze.products
),
totals AS (
    SELECT COUNT(*) AS total_products
    FROM flagged
)
SELECT
    t.total_products,
    COUNT_IF(desc_all_missing) AS missing_all_descriptive,
    COUNT_IF(phys_all_missing) AS missing_all_physical,
    COUNT_IF(
        (desc_any_missing AND NOT desc_all_missing)
        OR (phys_any_missing AND NOT phys_all_missing)
    ) AS missing_partial_in_either_group,
    COUNT_IF(desc_any_missing AND phys_any_missing) AS missing_across_both_groups,
    COUNT_IF(desc_all_missing AND phys_all_missing) AS missing_all_desc_and_all_phys,
    COUNT_IF(NOT desc_any_missing AND NOT phys_any_missing) AS complete_products
FROM flagged
CROSS JOIN totals AS t
GROUP BY t.total_products;

-- Validate numerical business rule
WITH typed AS (
    SELECT
        product_id,
        TRY_CAST(NULLIF(TRIM(product_name_lenght), '') AS INT) AS name_len,
        TRY_CAST(NULLIF(TRIM(product_description_lenght), '') AS INT) AS desc_len,
        TRY_CAST(NULLIF(TRIM(product_photos_qty), '') AS INT) AS photos_qty,
        TRY_CAST(NULLIF(TRIM(product_weight_g), '') AS DECIMAL(10,2)) AS weight_g,
        TRY_CAST(NULLIF(TRIM(product_length_cm), '') AS DECIMAL(10,2)) AS length_cm,
        TRY_CAST(NULLIF(TRIM(product_height_cm), '') AS DECIMAL(10,2)) AS height_cm,
        TRY_CAST(NULLIF(TRIM(product_width_cm), '') AS DECIMAL(10,2))  AS width_cm
    FROM olist_warehouse.bronze.products
),
metrics AS (
    SELECT 'product_name_lenght' AS column_name, name_len   AS val FROM typed WHERE name_len IS NOT NULL
    UNION ALL
    SELECT 'product_description_lenght', desc_len FROM typed WHERE desc_len IS NOT NULL
    UNION ALL
    SELECT 'product_photos_qty', photos_qty FROM typed WHERE photos_qty IS NOT NULL
    UNION ALL
    SELECT 'product_weight_g', weight_g FROM typed WHERE weight_g IS NOT NULL
    UNION ALL
    SELECT 'product_length_cm', length_cm FROM typed WHERE length_cm IS NOT NULL
    UNION ALL
    SELECT 'product_height_cm', height_cm FROM typed WHERE height_cm IS NOT NULL
    UNION ALL
    SELECT 'product_width_cm', width_cm FROM typed WHERE width_cm IS NOT NULL
),
thresholds AS (
    SELECT 'product_name_lenght' AS column_name, 100.0 AS p99_or_watch_cutoff
    UNION ALL SELECT 'product_description_lenght', 4000.0
    UNION ALL SELECT 'product_photos_qty', 15.0
    UNION ALL SELECT 'product_weight_g', 30000.0
    UNION ALL SELECT 'product_length_cm', 120.0
    UNION ALL SELECT 'product_height_cm', 100.0
    UNION ALL SELECT 'product_width_cm', 100.0
)
SELECT
    m.column_name,
    COUNT(*) AS populated_rows,
    SUM(CASE WHEN m.val < 0 THEN 1 ELSE 0 END) AS negative_count,
    SUM(CASE WHEN m.val = 0 THEN 1 ELSE 0 END) AS zero_count,
    MIN(m.val) AS min_val,
    APPROX_PERCENTILE(m.val, 0.50) AS median_val,
    APPROX_PERCENTILE(m.val, 0.99) AS p99_val,
    MAX(m.val) AS max_val,
    SUM(CASE WHEN m.val > th.p99_or_watch_cutoff THEN 1 ELSE 0 END) AS above_review_cutoff_count,
    th.p99_or_watch_cutoff AS review_cutoff
FROM metrics AS m
JOIN thresholds AS th
    ON m.column_name = th.column_name
GROUP BY m.column_name, th.p99_or_watch_cutoff
ORDER BY m.column_name;

-- Investigate zero weight records
SELECT
    product_id,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM olist_warehouse.bronze.products
WHERE TRY_CAST(NULLIF(TRIM(product_weight_g), '') AS DECIMAL(10,2)) = 0
ORDER BY product_id;

-- Product validation
WITH zero_weight_products AS (
    SELECT DISTINCT product_id
    FROM olist_warehouse.bronze.products
    WHERE TRY_CAST(NULLIF(TRIM(product_weight_g), '') AS DECIMAL(10,2)) = 0
)
SELECT
    z.product_id,
    COUNT(oi.order_id) AS order_item_rows,
    COUNT(DISTINCT oi.order_id) AS distinct_orders
FROM zero_weight_products AS z
LEFT JOIN olist_warehouse.bronze.order_items AS oi
    ON z.product_id = oi.product_id
GROUP BY z.product_id
ORDER BY order_item_rows DESC, z.product_id;
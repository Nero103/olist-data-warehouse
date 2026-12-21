-- Payments Profiling
WITH pay_src AS (
    SELECT
        payment_sequential AS payment_sequential_raw,
        payment_installments AS payment_installments_raw,
        payment_value AS payment_value_raw
    FROM olist_warehouse.bronze.payments
),
profiled AS (
    SELECT
        'payment_sequential' AS column_name,
        'INT' AS expected_silver_type,
        payment_sequential_raw AS raw_val,
        TRY_CAST(NULLIF(TRIM(payment_sequential_raw), '') AS INT) AS converted_num
    FROM pay_src

    UNION ALL

    SELECT
        'payment_installments' AS column_name,
        'INT' AS expected_silver_type,
        payment_installments_raw AS raw_val,
        TRY_CAST(NULLIF(TRIM(payment_installments_raw), '') AS INT) AS converted_num
    FROM pay_src

    UNION ALL

    SELECT
        'payment_value' AS column_name,
        'DECIMAL(10,2)' AS expected_silver_type,
        payment_value_raw AS raw_val,
        TRY_CAST(NULLIF(TRIM(payment_value_raw), '') AS DECIMAL(10,2)) AS converted_num
    FROM pay_src
)
SELECT
    column_name,
    expected_silver_type,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN raw_val IS NULL THEN 1 ELSE 0 END) AS null_values,
    SUM(CASE WHEN raw_val IS NOT NULL AND TRIM(raw_val) = '' THEN 1 ELSE 0 END) AS blank_values,
    SUM(CASE WHEN converted_num IS NOT NULL THEN 1 ELSE 0 END) AS valid_conversions,
    SUM(CASE
        WHEN raw_val IS NOT NULL
         AND TRIM(raw_val) <> ''
         AND converted_num IS NULL
        THEN 1 ELSE 0
    END) AS malformed_values,
    MIN(converted_num) AS min_converted_value,
    MAX(converted_num) AS max_converted_value
FROM profiled
GROUP BY column_name, expected_silver_type
ORDER BY column_name;

-- Payment business rule validity
WITH typed AS (
    SELECT
        order_id,
        payment_sequential,
        payment_installments,
        payment_value,
        TRY_CAST(NULLIF(TRIM(payment_sequential), '') AS INT) AS seq_num,
        TRY_CAST(NULLIF(TRIM(payment_installments), '') AS INT) AS inst_num,
        TRY_CAST(NULLIF(TRIM(payment_value), '') AS DECIMAL(10,2)) AS val_num
    FROM olist_warehouse.bronze.payments
),
total_rows AS (
    SELECT COUNT(*) AS evaluated_rows
    FROM typed
)
SELECT
    'payment_sequential <= 0' AS rule_name,
    'exception' AS severity,
    COUNT(*) AS finding_count,
    t.evaluated_rows
FROM typed
CROSS JOIN total_rows t
WHERE seq_num IS NOT NULL AND seq_num <= 0
GROUP BY t.evaluated_rows

UNION ALL

SELECT
    'payment_installments < 0',
    'exception',
    COUNT(*),
    t.evaluated_rows
FROM typed
CROSS JOIN total_rows t
WHERE inst_num IS NOT NULL AND inst_num < 0
GROUP BY t.evaluated_rows

UNION ALL

SELECT
    'payment_installments = 0',
    'informational',
    COUNT(*),
    t.evaluated_rows
FROM typed
CROSS JOIN total_rows t
WHERE inst_num IS NOT NULL AND inst_num = 0
GROUP BY t.evaluated_rows

UNION ALL

SELECT
    'payment_value < 0',
    'exception',
    COUNT(*),
    t.evaluated_rows
FROM typed
CROSS JOIN total_rows t
WHERE val_num IS NOT NULL AND val_num < 0
GROUP BY t.evaluated_rows

UNION ALL

SELECT
    'payment_value = 0',
    'informational',
    COUNT(*),
    t.evaluated_rows
FROM typed
CROSS JOIN total_rows t
WHERE val_num IS NOT NULL AND val_num = 0
GROUP BY t.evaluated_rows

ORDER BY severity, rule_name;

-- Inspecting matching rows
WITH typed AS (
    SELECT
        *,
        TRY_CAST(NULLIF(TRIM(payment_sequential), '') AS INT) AS seq_num,
        TRY_CAST(NULLIF(TRIM(payment_installments), '') AS INT) AS inst_num,
        TRY_CAST(NULLIF(TRIM(payment_value), '') AS DECIMAL(10,2)) AS val_num
    FROM olist_warehouse.bronze.payments
)
SELECT 'payment_sequential <= 0' AS rule_name, 'exception' AS severity, order_id, payment_type, payment_sequential, payment_installments, payment_value
FROM typed WHERE seq_num IS NOT NULL AND seq_num <= 0

UNION ALL

SELECT 'payment_installments < 0', 'exception', order_id, payment_type, payment_sequential, payment_installments, payment_value
FROM typed WHERE inst_num IS NOT NULL AND inst_num < 0

UNION ALL

SELECT 'payment_installments = 0', 'informational', order_id, payment_type, payment_sequential, payment_installments, payment_value
FROM typed WHERE inst_num IS NOT NULL AND inst_num = 0

UNION ALL

SELECT 'payment_value < 0', 'exception', order_id, payment_type, payment_sequential, payment_installments, payment_value
FROM typed WHERE val_num IS NOT NULL AND val_num < 0

UNION ALL

SELECT 'payment_value = 0', 'informational', order_id, payment_type, payment_sequential, payment_installments, payment_value
FROM typed WHERE val_num IS NOT NULL AND val_num = 0;

-- Payment type profiling
WITH normalized_keys AS (
    SELECT
        payment_type AS raw_payment_type,
        CASE
            WHEN payment_type IS NULL THEN '__NULL__'
            WHEN TRIM(payment_type) = '' THEN '__BLANK__'
            ELSE LOWER(REGEXP_REPLACE(TRIM(payment_type), '\\s+', '_'))
        END AS bucket_key,
        CASE
            WHEN payment_type IS NULL THEN 'NULL'
            WHEN TRIM(payment_type) = '' THEN 'BLANK / WHITESPACE'
            ELSE payment_type
        END AS display_value
    FROM olist_warehouse.bronze.payments
),
totals AS (
    SELECT COUNT(*) AS total_rows
    FROM olist_warehouse.bronze.payments
)
SELECT
    display_value AS payment_type_raw,
    COUNT(*) AS record_count,
    ROUND(100.0 * COUNT(*) / NULLIF(t.total_rows, 0), 4) AS pct_of_total,
    SUM(CASE WHEN raw_payment_type IS NULL THEN 1 ELSE 0 END) AS null_count,
    SUM(CASE WHEN raw_payment_type IS NOT NULL AND TRIM(raw_payment_type) = '' THEN 1 ELSE 0 END) AS blank_count,
    CASE
        WHEN raw_payment_type IS NULL THEN 'null'
        WHEN TRIM(raw_payment_type) = '' THEN 'blank'
        WHEN bucket_key IN ('credit_card', 'boleto', 'voucher', 'debit_card')
             AND raw_payment_type = bucket_key THEN 'expected'
        WHEN bucket_key IN ('credit_card', 'boleto', 'voucher', 'debit_card') THEN 'casing_or_spacing_variant'
        ELSE 'unexpected'
    END AS status_flag
FROM normalized_keys
CROSS JOIN totals AS t
GROUP BY
    display_value,
    raw_payment_type,
    bucket_key,
    t.total_rows
ORDER BY record_count DESC, payment_type_raw;

-- Investigate not defined
SELECT
    order_id,
    payment_type,
    payment_sequential,
    payment_installments,
    payment_value
FROM olist_warehouse.bronze.payments
WHERE LOWER(TRIM(payment_type)) = 'not_defined'
ORDER BY order_id, payment_sequential;

-- Check associate order
WITH target_orders AS (
    SELECT DISTINCT order_id
    FROM olist_warehouse.bronze.payments
    WHERE LOWER(TRIM(payment_type)) = 'not_defined'
),
payment_rollup AS (
    SELECT
        p.order_id,
        COUNT(*) AS total_payment_records,
        COUNT(DISTINCT CASE
            WHEN p.payment_type IS NULL THEN '__NULL__'
            WHEN TRIM(p.payment_type) = '' THEN '__BLANK__'
            ELSE LOWER(TRIM(p.payment_type))
        END) AS distinct_payment_types,
        STRING_AGG(DISTINCT COALESCE(p.payment_type), 'NULL'), ', ' AS payment_types_present,
        SUM(CASE WHEN LOWER(TRIM(p.payment_type)) <> 'not_defined' THEN 1 ELSE 0 END) AS other_payment_records,
        SUM(TRY_CAST(NULLIF(TRIM(p.payment_value), '') AS DECIMAL(10,2))) AS total_payment_value
    FROM olist_warehouse.bronze.payments p
    INNER JOIN target_orders t
        ON p.order_id = t.order_id
    GROUP BY p.order_id
)
SELECT
    pr.order_id,
    o.order_status,
    pr.total_payment_records,
    pr.other_payment_records,
    CASE WHEN pr.other_payment_records > 0 THEN TRUE ELSE FALSE END AS has_additional_payment_methods,
    pr.distinct_payment_types,
    pr.payment_types_present,
    pr.total_payment_value,
    CASE WHEN o.order_id IS NULL THEN TRUE ELSE FALSE END AS is_orphan_order
FROM payment_rollup pr
LEFT JOIN olist_warehouse.bronze.orders o
    ON pr.order_id = o.order_id
ORDER BY pr.order_id;

-- Payment to order reconcilliation
WITH orders_keys AS (
    SELECT DISTINCT order_id
    FROM olist_warehouse.bronze.orders
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
),
payments_base AS (
    SELECT
        p.order_id,
        o.order_id AS matched_order_id
    FROM olist_warehouse.bronze.payments p
    LEFT JOIN orders_keys o
        ON p.order_id = o.order_id
),
payment_stats AS (
    SELECT
        COUNT(*) AS total_payment_rows,
        COUNT(DISTINCT CASE
            WHEN order_id IS NOT NULL AND TRIM(order_id) <> ''
            THEN order_id
        END) AS distinct_orders_in_payments,
        SUM(CASE WHEN matched_order_id IS NOT NULL THEN 1 ELSE 0 END) AS payment_rows_with_matching_order,
        SUM(CASE WHEN matched_order_id IS NULL THEN 1 ELSE 0 END) AS payment_rows_without_matching_order
    FROM payments_base
),
order_gap AS (
    SELECT
        COUNT(*) AS total_distinct_orders,
        SUM(CASE WHEN p.order_id IS NULL THEN 1 ELSE 0 END) AS orders_with_no_payments
    FROM orders_keys o
    LEFT JOIN (
        SELECT DISTINCT order_id
        FROM olist_warehouse.bronze.payments
        WHERE order_id IS NOT NULL
          AND TRIM(order_id) <> ''
    ) p
        ON o.order_id = p.order_id
)
SELECT
    ps.total_payment_rows,
    ps.distinct_orders_in_payments,
    og.total_distinct_orders,
    ps.payment_rows_with_matching_order,
    ps.payment_rows_without_matching_order,
    og.orders_with_no_payments
FROM payment_stats ps
CROSS JOIN order_gap og;

-- Payment amount reconcilliation
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_row_count,
        SUM(TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2)))         AS sum_item_price,
        SUM(TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2))) AS sum_freight_value,
        SUM(
            COALESCE(TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2)), 0)
          + COALESCE(TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2)), 0)
        ) AS items_plus_freight_total
    FROM olist_warehouse.bronze.order_items
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        COUNT(*) AS payment_row_count,
        SUM(TRY_CAST(NULLIF(TRIM(payment_value), '') AS DECIMAL(10,2))) AS sum_payment_value
    FROM olist_warehouse.bronze.payments
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
    GROUP BY order_id
),
reconciled AS (
    SELECT
        COALESCE(i.order_id, p.order_id) AS order_id,
        i.order_id IS NOT NULL AS has_items,
        p.order_id IS NOT NULL AS has_payments,
        COALESCE(i.sum_item_price, 0) AS sum_item_price,
        COALESCE(i.sum_freight_value, 0) AS sum_freight_value,
        COALESCE(i.items_plus_freight_total, 0) AS items_plus_freight_total,
        COALESCE(p.sum_payment_value, 0) AS sum_payment_value,
        COALESCE(p.sum_payment_value, 0) - COALESCE(i.items_plus_freight_total, 0) AS payment_minus_items_diff
    FROM item_totals AS i
    FULL OUTER JOIN payment_totals p
        ON i.order_id = p.order_id
)
SELECT
    COUNT(*) AS total_orders_evaluated,
    SUM(CASE WHEN has_items AND has_payments AND payment_minus_items_diff = 0 THEN 1 ELSE 0 END) AS exact_match_orders,
    SUM(CASE WHEN has_items AND has_payments AND payment_minus_items_diff > 0 THEN 1 ELSE 0 END) AS payment_gt_items_orders,
    SUM(CASE WHEN has_items AND has_payments AND payment_minus_items_diff < 0 THEN 1 ELSE 0 END) AS payment_lt_items_orders,
    SUM(CASE WHEN has_items AND NOT has_payments THEN 1 ELSE 0 END) AS items_only_no_payments,
    SUM(CASE WHEN has_payments AND NOT has_items THEN 1 ELSE 0 END) AS payments_only_no_items,
    MIN(payment_minus_items_diff) AS min_diff,
    MAX(payment_minus_items_diff) AS max_diff
FROM reconciled;

-- Monetary mismatches
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_row_count,
        SUM(TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2))) AS sum_item_price,
        SUM(TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2))) AS sum_freight_value,
        SUM(
            COALESCE(TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2)), 0)
          + COALESCE(TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2)), 0)
        ) AS items_plus_freight_total
    FROM olist_warehouse.bronze.order_items
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        COUNT(*) AS payment_row_count,
        SUM(TRY_CAST(NULLIF(TRIM(payment_value), '') AS DECIMAL(10,2))) AS sum_payment_value
    FROM olist_warehouse.bronze.payments
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
    GROUP BY order_id
),
reconciled AS (
    SELECT
        COALESCE(i.order_id, p.order_id) AS order_id,
        o.order_status,
        (i.order_id IS NOT NULL) AS has_items,
        (p.order_id IS NOT NULL) AS has_payments,
        COALESCE(i.sum_item_price, 0) AS sum_item_price,
        COALESCE(i.sum_freight_value, 0) AS sum_freight_value,
        COALESCE(i.items_plus_freight_total, 0) AS items_plus_freight_total,
        COALESCE(p.sum_payment_value, 0) AS sum_payment_value,
        COALESCE(p.sum_payment_value, 0) - COALESCE(i.items_plus_freight_total, 0) AS payment_minus_items_diff,
        COALESCE(p.payment_row_count, 0) AS payment_row_count,
        COALESCE(i.item_row_count, 0) AS item_row_count
    FROM item_totals AS i
    FULL OUTER JOIN payment_totals p
        ON i.order_id = p.order_id
    LEFT JOIN olist_warehouse.bronze.orders o
        ON COALESCE(i.order_id, p.order_id) = o.order_id
)
SELECT
    order_id,
    order_status,
    sum_item_price,
    sum_freight_value,
    items_plus_freight_total,
    sum_payment_value,
    payment_minus_items_diff,
    payment_row_count,
    item_row_count
FROM reconciled
WHERE has_items = TRUE
  AND has_payments = TRUE
  AND payment_minus_items_diff <> 0
ORDER BY ABS(payment_minus_items_diff) DESC
LIMIT 20;

-- payment composition
WITH item_totals AS (
    SELECT
        order_id,
        SUM(
            COALESCE(TRY_CAST(NULLIF(TRIM(price), '') AS DECIMAL(10,2)), 0)
          + COALESCE(TRY_CAST(NULLIF(TRIM(freight_value), '') AS DECIMAL(10,2)), 0)
        ) AS items_plus_freight_total
    FROM olist_warehouse.bronze.order_items
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        COUNT(*) AS payment_row_count,
        SUM(TRY_CAST(NULLIF(TRIM(payment_value), '') AS DECIMAL(10,2))) AS sum_payment_value
    FROM olist_warehouse.bronze.payments
    WHERE order_id IS NOT NULL
      AND TRIM(order_id) <> ''
    GROUP BY order_id
),
mismatched_orders AS (
    SELECT
        i.order_id,
        p.sum_payment_value - i.items_plus_freight_total AS payment_minus_items_diff,
        ABS(p.sum_payment_value - i.items_plus_freight_total) AS abs_diff
    FROM item_totals AS i
    INNER JOIN payment_totals AS p
        ON i.order_id = p.order_id
    WHERE p.sum_payment_value - i.items_plus_freight_total <> 0
)
SELECT
    COALESCE(NULLIF(TRIM(p.payment_type), ''), '__NULL_OR_BLANK__') AS payment_type,
    COUNT(DISTINCT m.order_id) AS mismatched_orders,
    COUNT(*) AS payment_rows,
    SUM(TRY_CAST(NULLIF(TRIM(p.payment_value), '') AS DECIMAL(10,2))) AS total_payment_value,
    ROUND(AVG(m.abs_diff), 4) AS avg_abs_difference,
    MAX(m.abs_diff) AS max_abs_difference,
    MIN(TRY_CAST(NULLIF(TRIM(p.payment_value), '') AS DECIMAL(10,2))) AS min_payment_value,
    MAX(TRY_CAST(NULLIF(TRIM(p.payment_value), '') AS DECIMAL(10,2))) AS max_payment_value,
    MIN(TRY_CAST(NULLIF(TRIM(p.payment_sequential), '') AS INT)) AS min_payment_sequence,
    MAX(TRY_CAST(NULLIF(TRIM(p.payment_sequential), '') AS INT)) AS max_payment_sequence,
    ROUND(AVG(TRY_CAST(NULLIF(TRIM(p.payment_installments), '') AS DOUBLE)), 2) AS avg_installments,
    MAX(TRY_CAST(NULLIF(TRIM(p.payment_installments), '') AS INT)) AS max_installments
FROM mismatched_orders m
INNER JOIN olist_warehouse.bronze.payments p
    ON m.order_id = p.order_id
GROUP BY 1
ORDER BY mismatched_orders DESC, total_payment_value DESC;
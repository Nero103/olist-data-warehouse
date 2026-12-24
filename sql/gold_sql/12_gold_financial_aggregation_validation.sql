WITH item_totals AS (
    SELECT
        order_id,
        SUM(price) AS total_item_price,
        SUM(freight_value) AS total_freight,
        SUM(price + freight_value) AS total_order_items
    FROM olist_warehouse.gold.fact_order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM olist_warehouse.gold.fact_payments
    GROUP BY order_id
)
SELECT
    COUNT(*) AS orders_with_items_and_payments,
    SUM(i.total_item_price) AS total_item_price,
    SUM(i.total_freight) AS total_freight,
    SUM(i.total_order_items) AS total_item_plus_freight,
    SUM(p.total_payment_value) AS total_payment_value,
    SUM(i.total_order_items - p.total_payment_value) AS net_difference
FROM item_totals AS i
INNER JOIN payment_totals AS p
    ON i.order_id = p.order_id;

-- Validate the individual reconciliation categorie
WITH item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS total_items
    FROM olist_warehouse.gold.fact_order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payments
    FROM olist_warehouse.gold.fact_payments
    GROUP BY order_id
)
SELECT
    CASE
        WHEN i.order_id IS NULL THEN 'payment_only'
        WHEN p.order_id IS NULL THEN 'item_only'
        WHEN ABS(i.total_items - p.total_payments) < 0.01 THEN 'exact_match'
        WHEN p.total_payments > i.total_items THEN 'payment_greater'
        ELSE 'payment_lower'
    END AS reconciliation_status,
    COUNT(*) AS order_count
FROM item_totals AS i
FULL OUTER JOIN payment_totals AS p
    ON i.order_id = p.order_id
GROUP BY
    CASE
        WHEN i.order_id IS NULL THEN 'payment_only'
        WHEN p.order_id IS NULL THEN 'item_only'
        WHEN ABS(i.total_items - p.total_payments) < 0.01 THEN 'exact_match'
        WHEN p.total_payments > i.total_items THEN 'payment_greater'
        ELSE 'payment_lower'
    END
ORDER BY reconciliation_status;

-- Validate fact-level financial totals
SELECT
    'order_items' AS fact_table,
    COUNT(*) AS record_count,
    SUM(price) AS total_price,
    SUM(freight_value) AS total_freight,
    SUM(price + freight_value) AS total_amount
FROM olist_warehouse.gold.fact_order_items

UNION ALL

SELECT
    'payments',
    COUNT(*),
    SUM(payment_value),
    NULL,
    SUM(payment_value)
FROM olist_warehouse.gold.fact_payments;

-- Confirm Silver-to-Gold financial preservation
SELECT
    'silver_order_items' AS table_name,
    COUNT(*) AS record_count,
    SUM(price) AS total_price,
    SUM(freight_value) AS total_freight
FROM olist_warehouse.silver.order_items

UNION ALL

SELECT
    'gold_order_items',
    COUNT(*),
    SUM(price),
    SUM(freight_value)
FROM olist_warehouse.gold.fact_order_items

UNION ALL

SELECT
    'silver_payments',
    COUNT(*),
    SUM(payment_value),
    NULL
FROM olist_warehouse.silver.payments

UNION ALL

SELECT
    'gold_payments',
    COUNT(*),
    SUM(payment_value),
    NULL
FROM olist_warehouse.gold.fact_payments;

-- Validate Gold delivery metrics
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN delivery_delay_calendar_days IS NULL THEN 1 ELSE 0 END) AS missing_delivery_delays,
    SUM(CASE WHEN delivery_delay_calendar_days < 0 THEN 1 ELSE 0 END) AS early_orders,
    SUM(CASE WHEN delivery_delay_calendar_days = 0 THEN 1 ELSE 0 END) AS on_time_orders,
    SUM(CASE WHEN delivery_delay_calendar_days > 0 THEN 1 ELSE 0 END) AS late_orders,
    SUM(
        CASE
            WHEN delivery_delay_calendar_days IS NOT NULL
             AND delivery_delay_calendar_days <>
                 DATEDIFF(
                     CAST(order_delivered_customer_date AS DATE),
                     CAST(order_estimated_delivery_date AS DATE)
                 )
            THEN 1 ELSE 0
        END
    ) AS inconsistent_calendar_delays
FROM olist_warehouse.gold.fact_orders;

-- Validate order-level delivery durations
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN delivery_duration_days IS NULL THEN 1 ELSE 0 END) AS missing_actual_durations,
    SUM(CASE WHEN estimated_delivery_duration_days IS NULL THEN 1 ELSE 0 END) AS missing_estimated_durations,
    SUM(
        CASE
            WHEN delivery_duration_days IS NOT NULL
             AND ABS(
                 delivery_duration_days -
                 TIMESTAMPDIFF(
                     SECOND,
                     order_purchase_timestamp,
                     order_delivered_customer_date
                 ) / 86400.0
             ) > 0.000001
            THEN 1 ELSE 0
        END
    ) AS inconsistent_actual_durations,
    SUM(
        CASE
            WHEN estimated_delivery_duration_days IS NOT NULL
             AND ABS(
                 estimated_delivery_duration_days -
                 TIMESTAMPDIFF(
                     SECOND,
                     order_purchase_timestamp,
                     order_estimated_delivery_date
                 ) / 86400.0
             ) > 0.000001
            THEN 1 ELSE 0
        END
    ) AS inconsistent_estimated_durations
FROM olist_warehouse.gold.fact_orders;
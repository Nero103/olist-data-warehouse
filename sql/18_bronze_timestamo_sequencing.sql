WITH bronze_ts_seq AS(
    SELECT
        TRY_CAST(NULLIF(TRIM(order_approved_at), '') AS TIMESTAMP) AS approved_ts,
        TRY_CAST(NULLIF(TRIM(order_purchase_timestamp), '') AS TIMESTAMP) AS purchase_ts,
        TRY_CAST(NULLIF(TRIM(order_delivered_carrier_date), '') AS TIMESTAMP) AS carrier_ts,
        TRY_CAST(NULLIF(TRIM(order_delivered_customer_date), '') AS TIMESTAMP) AS delivery_ts
    FROM olist_warehouse.bronze.orders
)
SELECT
    'Approval vs. Purchase' AS relationship,
    'Approval >= Purchase' AS expected,
    COUNT(*) AS rows_evaluated,
    COUNT(*) FILTER (WHERE approved_ts < purchase_ts) AS violations 
FROM bronze_ts_seq
WHERE approved_ts IS NOT NULL
AND purchase_ts IS NOT NULL

UNION ALL

SELECT
    'Carrier handoff vs. Purchase' AS relationship,
    'Carrier >= Purchase' AS expected,
    COUNT(*) AS rows_evaluated,
    COUNT(*) FILTER (WHERE carrier_ts < purchase_ts) AS violations 
FROM bronze_ts_seq
WHERE carrier_ts IS NOT NULL
AND purchase_ts IS NOT NULL

UNION ALL

SELECT
    'Customer delivery vs. Carrier handoff' AS relationship,
    'Customer delivery >= Carrier handoff' AS expected,
    COUNT(*) AS rows_evaluated,
    COUNT(*) FILTER (WHERE delivery_ts < carrier_ts) AS violations 
FROM bronze_ts_seq
WHERE delivery_ts IS NOT NULL
AND carrier_ts IS NOT NULL;

-- Investigate exceptions

WITH parsed_orders AS (
    SELECT
        order_id,
        order_status,
        order_purchase_timestamp,
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date,
        TRY_CAST(order_purchase_timestamp AS TIMESTAMP)      AS purchase_ts,
        TRY_CAST(order_approved_at AS TIMESTAMP)             AS approved_ts,
        TRY_CAST(order_delivered_carrier_date AS TIMESTAMP)  AS carrier_ts,
        TRY_CAST(order_delivered_customer_date AS TIMESTAMP) AS customer_ts
    FROM olist_warehouse.bronze.orders
)
SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    'Approval vs. purchase (approved_at < purchase_timestamp)' AS violated_rule
FROM parsed_orders
WHERE approved_ts IS NOT NULL
  AND purchase_ts IS NOT NULL
  AND approved_ts < purchase_ts

UNION ALL

SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    'Carrier handoff vs. purchase (delivered_carrier_date < purchase_timestamp)' AS violated_rule
FROM parsed_orders
WHERE carrier_ts IS NOT NULL
  AND purchase_ts IS NOT NULL
  AND carrier_ts < purchase_ts

UNION ALL

SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    'Customer delivery vs. carrier handoff (delivered_customer_date < delivered_carrier_date)' AS violated_rule
FROM parsed_orders
WHERE customer_ts IS NOT NULL
  AND carrier_ts IS NOT NULL
  AND customer_ts < carrier_ts

ORDER BY
    order_id,
    violated_rule;
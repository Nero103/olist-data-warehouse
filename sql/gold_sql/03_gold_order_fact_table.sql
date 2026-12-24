DROP TABLE IF EXISTS olist_warehouse.gold.fact_orders;

CREATE TABLE IF NOT EXISTS olist_warehouse.gold.fact_orders (
    order_id STRING,
    customer_key STRING,
    order_status STRING,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    missing_lifecycle_timestamp_flag BOOLEAN,
    carrier_before_purchase_flag BOOLEAN,
    delivery_before_carrier_flag BOOLEAN,
    delivery_duration_days DOUBLE,
    estimated_delivery_duration_days DOUBLE,
    delivery_delay_days DOUBLE
) USING DELTA;

ALTER TABLE olist_warehouse.gold.fact_orders
ADD COLUMN delivery_delay_calendar_days BIGINT;

UPDATE olist_warehouse.gold.fact_orders
SET delivery_delay_calendar_days =
    CASE
        WHEN order_delivered_customer_date IS NOT NULL
             AND order_estimated_delivery_date IS NOT NULL
        THEN DATEDIFF(
            CAST(order_delivered_customer_date AS DATE),
            CAST(order_estimated_delivery_date AS DATE)
        )
        ELSE NULL
    END;


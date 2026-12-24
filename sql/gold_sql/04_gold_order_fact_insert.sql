INSERT INTO olist_warehouse.gold.fact_orders (
    order_id,
    customer_key,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    missing_lifecycle_timestamp_flag,
    carrier_before_purchase_flag,
    delivery_before_carrier_flag,
    delivery_duration_days,
    estimated_delivery_duration_days,
    delivery_delay_days
)
SELECT order_id,
        dm.customer_key AS customer_key,
        order_status,
        order_purchase_timestamp,
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        missing_lifecycle_timestamp_flag,
        carrier_before_purchase_flag,
        delivery_before_carrier_flag,
        CASE 
            WHEN order_purchase_timestamp IS NOT NULL AND order_delivered_customer_date IS NOT NULL THEN 
            TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_delivered_customer_date) / 86400.0 ELSE NULL
            END AS delivery_duration_days,
        CASE 
            WHEN order_purchase_timestamp IS NOT NULL AND order_estimated_delivery_date IS NOT NULL THEN
            TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_estimated_delivery_date) / 86400.0 ELSE NULL
            END AS estimated_delivery_duration_days,
        CASE 
            WHEN order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL THEN 
            TIMESTAMPDIFF(SECOND, order_estimated_delivery_date, order_delivered_customer_date) / 86400.0 ELSE NULL
            END AS delivery_delay_days
FROM olist_warehouse.silver.orders AS o  
LEFT JOIN olist_warehouse.gold.dim_customers AS dm
ON o.customer_id = dm.customer_id;
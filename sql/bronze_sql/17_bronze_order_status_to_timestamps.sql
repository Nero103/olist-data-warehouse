-- data quality finding

SELECT order_status,
    COUNT(*) AS order_count,
    COUNT_IF(order_approved_at IS NULL) AS missing_approvals,
    COUNT_IF(order_delivered_carrier_date IS NULL) AS missing_carriers,
    COUNT_IF(order_delivered_customer_date IS NULL) AS missing_customer_delivery
FROM olist_warehouse.bronze.orders
GROUP BY order_status
ORDER BY order_count DESC, order_status;

-- Delivery Expectations
SELECT order_id,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_purchase_timestamp
FROM olist_warehouse.bronze.orders
WHERE order_status = 'delivered' 
    AND (order_approved_at IS NULL
    OR order_delivered_carrier_date IS NULL
    OR order_delivered_customer_date IS NULL);

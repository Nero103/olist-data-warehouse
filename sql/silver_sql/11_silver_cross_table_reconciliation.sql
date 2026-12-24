-- Order Items -> Orders
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT oi.order_id) AS distinct_order_ids,
       SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END) AS orphan_order_items
FROM olist_warehouse.silver.order_items AS oi
LEFT JOIN olist_warehouse.silver.orders AS o
ON oi.order_id = o.order_id;

-- Order Items -> Product
SELECT COUNT(*) AS total_rows,
    COUNT(DISTINCT oi.product_id) AS distinct_product_ids,
    SUM(CASE WHEN p.product_id IS NULL THEN 1 ELSE 0 END) AS orphan_order_items
FROM olist_warehouse.silver.order_items AS oi
LEFT JOIN olist_warehouse.silver.products AS p
ON oi.product_id = p.product_id;

-- Payments -> Orders
SELECT COUNT(*) AS total_payment_records,
    COUNT(DISTINCT p.order_id) AS distinct_order_ids,
    SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END) AS orphan_payments
FROM olist_warehouse.silver.payments AS p
LEFT JOIN olist_warehouse.silver.orders AS o 
ON p.order_id = o.order_id;

-- Orders -> Customers
SELECT COUNT(*) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS distinct_customer_ids,
    SUM(CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END) AS orphan_orders
FROM olist_warehouse.silver.orders AS o 
LEFT JOIN olist_warehouse.silver.customers AS c
ON o.customer_id = c.customer_id;

-- Validate Silver rows agaunst Bronze rows
SELECT 'order' AS table_name,
    (SELECT COUNT(*) FROM olist_warehouse.bronze.orders) AS bronze_rows,
    (SELECT COUNT(*) FROM olist_warehouse.silver.orders) AS silver_rows
UNION ALL
SELECT 'order_items',
    (SELECT COUNT(*) FROM olist_warehouse.bronze.order_items),
    (SELECT COUNT(*) FROM olist_warehouse.silver.order_items)
UNION ALL
SELECT 'payments',
    (SELECT COUNT(*) FROM olist_warehouse.bronze.payments),
    (SELECT COUNT(*) FROM olist_warehouse.silver.payments)
UNION ALL
SELECT 'customers',
    (SELECT COUNT(*) FROM olist_warehouse.bronze.customers),
    (SELECT COUNT(*) FROM olist_warehouse.silver.customers)
UNION ALL
SELECT 'products',
    (SELECT COUNT(*) FROM olist_warehouse.bronze.products),
    (SELECT COUNT(*) FROM olist_warehouse.silver.products);

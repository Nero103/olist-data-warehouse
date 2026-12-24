SELECT 'orders' AS table_name,
       (SELECT COUNT(*) FROM olist_warehouse.silver.orders) AS silver_rows,
       (SELECT COUNT(*) FROM olist_warehouse.gold.fact_orders) AS gold_rows

UNION ALL

SELECT 'order_items',
       (SELECT COUNT(*) FROM olist_warehouse.silver.order_items),
       (SELECT COUNT(*) FROM olist_warehouse.gold.fact_order_items)

UNION ALL

SELECT 'payments',
       (SELECT COUNT(*) FROM olist_warehouse.silver.payments),
       (SELECT COUNT(*) FROM olist_warehouse.gold.fact_payments)

UNION ALL

SELECT 'customers',
       (SELECT COUNT(*) FROM olist_warehouse.silver.customers),
       (SELECT COUNT(*) FROM olist_warehouse.gold.dim_customers)

UNION ALL

SELECT 'products',
       (SELECT COUNT(*) FROM olist_warehouse.silver.products),
       (SELECT COUNT(*) FROM olist_warehouse.gold.dim_products);

-- Validate foreign key
SELECT
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT f.product_key) AS distinct_product_keys,
    SUM(CASE WHEN d.product_key IS NULL THEN 1 ELSE 0 END) AS unmatched_product_keys
FROM olist_warehouse.gold.fact_order_items AS f
LEFT JOIN olist_warehouse.gold.dim_products AS d
    ON f.product_key = d.product_key;

-- Validate customer dimension
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT f.customer_key) AS distinct_customer_keys,
    SUM(CASE WHEN d.customer_key IS NULL THEN 1 ELSE 0 END) AS unmatched_customer_keys
FROM olist_warehouse.gold.fact_orders AS f
LEFT JOIN olist_warehouse.gold.dim_customers AS d
    ON f.customer_key = d.customer_key;

-- Validate payment-to-order
SELECT
    COUNT(*) AS total_payments,
    COUNT(DISTINCT p.order_id) AS distinct_payment_orders,
    SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END) AS unmatched_payments
FROM olist_warehouse.gold.fact_payments AS p
LEFT JOIN olist_warehouse.gold.fact_orders AS o
    ON p.order_id = o.order_id;

-- Validate order-item to order
SELECT
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT i.order_id) AS distinct_item_orders,
    SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END) AS unmatched_order_items
FROM olist_warehouse.gold.fact_order_items AS i
LEFT JOIN olist_warehouse.gold.fact_orders AS o
    ON i.order_id = o.order_id;
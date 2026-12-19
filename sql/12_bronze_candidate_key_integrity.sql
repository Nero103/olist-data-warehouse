-- Run each one at a time

-- Orders
SELECT COUNT(*) AS total_rows,
    (SELECT COUNT(*) 
    FROM olist_warehouse.bronze.orders 
    WHERE order_id IS NULL) AS null_key_rows,
    COUNT(DISTINCT order_id) AS distinct_keys,
    COUNT(order_id) - COUNT(DISTINCT order_id) AS duplicate_keys
FROM olist_warehouse.bronze.orders;

-- Order Items
WITH grouped_keys AS (
SELECT order_id,
    order_item_id,
    COUNT(*) AS key_occurences
FROM olist_warehouse.bronze.order_items
GROUP BY order_id, order_item_id
)
SELECT SUM(key_occurences) AS total_rows,
    SUM(CASE WHEN order_id IS NULL OR order_item_id IS NULL THEN key_occurences ELSE 0 END) AS null_key_rows,
    COUNT(DISTINCT order_id, order_item_id) AS distinct_keys,
    SUM(key_occurences) - COUNT(DISTINCT order_id, order_item_id) AS duplicate_keys 
FROM grouped_keys;

-- Payments
WITH grouped_op_keys AS (
SELECT order_id,
    payment_sequential,
    COUNT(*) AS comp_occurences
FROM olist_warehouse.bronze.payments
GROUP BY order_id, payment_sequential
)
SELECT SUM(comp_occurences) AS total_rows,
    SUM(CASE WHEN order_id IS NULL OR payment_sequential IS NULL THEN comp_occurences ELSE 0 END) AS null_key_rows,
    COUNT(DISTINCT order_id, payment_sequential) AS distinct_keys,
    SUM(comp_occurences) - COUNT(DISTINCT order_id, payment_sequential) AS duplicate_keys 
FROM grouped_op_keys;

-- Customers
SELECT COUNT(*) AS total_rows,
    (SELECT COUNT(*) 
    FROM olist_warehouse.bronze.customers 
    WHERE customer_id IS NULL) AS null_key_rows,
    COUNT(DISTINCT customer_id) AS distinct_keys,
    COUNT(customer_id) - COUNT(DISTINCT customer_id) AS duplicate_keys
FROM olist_warehouse.bronze.customers;

-- Products
SELECT COUNT(*) AS total_rows,
    (SELECT COUNT(*) 
    FROM olist_warehouse.bronze.products 
    WHERE product_id IS NULL) AS null_key_rows,
    COUNT(DISTINCT product_id) AS distinct_keys,
    COUNT(product_id) - COUNT(DISTINCT product_id) AS duplicate_keys
FROM olist_warehouse.bronze.products;
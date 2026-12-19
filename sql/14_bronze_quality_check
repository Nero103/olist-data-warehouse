WITH actual_counts AS (
    SELECT 'Orders' AS table_name, COUNT(*) AS count FROM olist_warehouse.bronze.orders
    UNION ALL
    SELECT 'Order_Items', COUNT(*) AS count FROM olist_warehouse.bronze.order_items
    UNION ALL
    SELECT 'Payments', COUNT(*) AS count FROM olist_warehouse.bronze.payments
    UNION ALL
    SELECT 'Customers', COUNT(*) AS count FROM olist_warehouse.bronze.customers
    UNION ALL
    SELECT 'Products', COUNT(*) AS count FROM olist_warehouse.bronze.products
),
combined AS (
    SELECT table_name, count
    FROM actual_counts
    UNION ALL
    SELECT 'Total_Bronze_Count', SUM(count) AS total_count
    FROM actual_counts 
)
SELECT *
FROM combined
ORDER BY count ASC;

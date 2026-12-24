SELECT
    'orders' AS table_name,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN source_file IS NULL THEN 1 ELSE 0 END) AS null_source_file,
    SUM(CASE WHEN source_file_modified_at IS NULL THEN 1 ELSE 0 END) AS null_modified_at,
    SUM(CASE WHEN ingested_at IS NULL THEN 1 ELSE 0 END) AS null_ingested_at,
    SUM(CASE WHEN ingestion_batch_id IS NULL THEN 1 ELSE 0 END) AS null_batch_id
FROM olist_warehouse.silver.orders
UNION ALL
SELECT 'order_items', COUNT(*),
    SUM(CASE WHEN source_file IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN source_file_modified_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingested_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingestion_batch_id IS NULL THEN 1 ELSE 0 END)
FROM olist_warehouse.silver.order_items
UNION ALL
SELECT 'payments', COUNT(*),
    SUM(CASE WHEN source_file IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN source_file_modified_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingested_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingestion_batch_id IS NULL THEN 1 ELSE 0 END)
FROM olist_warehouse.silver.payments
UNION ALL
SELECT 'customers', COUNT(*),
    SUM(CASE WHEN source_file IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN source_file_modified_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingested_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingestion_batch_id IS NULL THEN 1 ELSE 0 END)
FROM olist_warehouse.silver.customers
UNION ALL
SELECT 'products', COUNT(*),
    SUM(CASE WHEN source_file IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN source_file_modified_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingested_at IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ingestion_batch_id IS NULL THEN 1 ELSE 0 END)
FROM olist_warehouse.silver.products;
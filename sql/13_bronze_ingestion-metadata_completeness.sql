-- Run each query one at a time

-- Orders
WITH metadata_metrics AS(
    SELECT 'Source File' AS metadata_name, COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.orders WHERE source_file IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.orders
    UNION ALL
    SELECT 'Source File Modified At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.orders WHERE source_file_modified_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.orders
    UNION ALL
    SELECT 'Ingested At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.orders WHERE ingested_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.orders
    UNION ALL
    SELECT 'Ingestion Batch ID', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.orders WHERE ingestion_batch_id IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.orders
)
SELECT 
    metadata_name,
    total_rows,
    null_rows
FROM metadata_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(_rescued_data) AS populated_rescued_rows,
    COUNT(*) - COUNT(_rescued_data) AS null_rescued_rows
FROM olist_warehouse.bronze.orders;

-- Order Items
WITH metadata_metrics AS(
    SELECT 'Source File' AS metadata_name, COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.order_items WHERE source_file IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.order_items
    UNION ALL
    SELECT 'Source File Modified At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.order_items WHERE source_file_modified_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.order_items
    UNION ALL
    SELECT 'Ingested At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.order_items WHERE ingested_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.order_items
    UNION ALL
    SELECT 'Ingestion Batch ID', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.order_items WHERE ingestion_batch_id IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.order_items
)
SELECT 
    metadata_name,
    total_rows,
    null_rows
FROM metadata_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(_rescued_data) AS populated_rescued_rows,
    COUNT(*) - COUNT(_rescued_data) AS null_rescued_rows
FROM olist_warehouse.bronze.order_items;

-- Payments
WITH metadata_metrics AS(
    SELECT 'Source File' AS metadata_name, COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.payments WHERE source_file IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.payments
    UNION ALL
    SELECT 'Source File Modified At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.payments WHERE source_file_modified_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.payments
    UNION ALL
    SELECT 'Ingested At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.payments WHERE ingested_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.payments
    UNION ALL
    SELECT 'Ingestion Batch ID', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.payments WHERE ingestion_batch_id IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.payments
)
SELECT 
    metadata_name,
    total_rows,
    null_rows
FROM metadata_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(_rescued_data) AS populated_rescued_rows,
    COUNT(*) - COUNT(_rescued_data) AS null_rescued_rows
FROM olist_warehouse.bronze.payments;

-- Customers
WITH metadata_metrics AS(
    SELECT 'Source File' AS metadata_name, COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.customers WHERE source_file IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.customers
    UNION ALL
    SELECT 'Source File Modified At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.customers WHERE source_file_modified_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.customers
    UNION ALL
    SELECT 'Ingested At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.customers WHERE ingested_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.customers
    UNION ALL
    SELECT 'Ingestion Batch ID', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.customers WHERE ingestion_batch_id IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.customers
)
SELECT 
    metadata_name,
    total_rows,
    null_rows
FROM metadata_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(_rescued_data) AS populated_rescued_rows,
    COUNT(*) - COUNT(_rescued_data) AS null_rescued_rows
FROM olist_warehouse.bronze.customers;

-- Products
WITH metadata_metrics AS(
    SELECT 'Source File' AS metadata_name, COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.products WHERE source_file IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.products
    UNION ALL
    SELECT 'Source File Modified At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.products WHERE source_file_modified_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.products
    UNION ALL
    SELECT 'Ingested At', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.products WHERE ingested_at IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.products
    UNION ALL
    SELECT 'Ingestion Batch ID', COUNT(*) AS total_rows, (SELECT COUNT(*) FROM olist_warehouse.bronze.products WHERE ingestion_batch_id IS NULL)
    AS null_rows
    FROM olist_warehouse.bronze.products
)
SELECT 
    metadata_name,
    total_rows,
    null_rows
FROM metadata_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(_rescued_data) AS populated_rescued_rows,
    COUNT(*) - COUNT(_rescued_data) AS null_rescued_rows
FROM olist_warehouse.bronze.products;
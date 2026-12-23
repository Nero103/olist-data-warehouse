INSERT INTO olist_warehouse.silver.order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value,
    nonpositive_item_id_flag,
    nonpositive_price_flag,
    negative_freight_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
)
WITH casted_order_items AS (
    SELECT order_id,
        product_id,
        seller_id,
        TRY_CAST(order_item_id AS INT) AS order_item_id,
        TRY_CAST(shipping_limit_date AS TIMESTAMP) AS shipping_limit_date,
        TRY_CAST(price AS DECIMAL(10,2)) AS price,
        TRY_CAST(freight_value AS DECIMAL(10,2)) AS freight_value,
        source_file,
        source_file_modified_at,
        ingested_at,
        ingestion_batch_id
    FROM olist_warehouse.bronze.order_items
)
SELECT order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value,
    CASE WHEN order_item_id <= 0 THEN TRUE ELSE FALSE END AS nonpositive_item_id_flag,
    CASE WHEN price <= 0 THEN TRUE ELSE FALSE END AS nonpositive_price_flag,
    CASE WHEN freight_value < 0 THEN TRUE ELSE FALSE END AS negative_freight_flag, 
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM casted_order_items;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, order_item_id) AS unique_composite_keys,
    SUM(CASE WHEN nonpositive_item_id_flag THEN 1 ELSE 0 END) AS nonpositive_item_ids,
    SUM(CASE WHEN nonpositive_price_flag THEN 1 ELSE 0 END) AS nonpositive_prices,
    SUM(CASE WHEN negative_freight_flag THEN 1 ELSE 0 END) AS negative_freight_values
FROM olist_warehouse.silver.order_items;
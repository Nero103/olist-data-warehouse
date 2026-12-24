INSERT INTO olist_warehouse.gold.fact_order_items (
    order_id,
    order_item_id,
    product_key,
    seller_id,
    shipping_limit_date,
    price,
    freight_value,
    nonpositive_item_id_flag,
    nonpositive_price_flag,
    negative_freight_flag
)
SELECT oi.order_id,
    oi.order_item_id,
    p.product_key,
    oi.seller_id,
    oi.shipping_limit_date,
    oi.price,
    oi.freight_value,
    oi.nonpositive_item_id_flag,
    oi.nonpositive_price_flag,
    oi.negative_freight_flag
FROM olist_warehouse.silver.order_items AS oi
LEFT JOIN olist_warehouse.gold.dim_products AS p
ON oi.product_id = p.product_id;

-- Validate
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id)) AS unique_order_items,
    COUNT(DISTINCT product_key) AS unique_products,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_ids,
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS null_product_keys,
    SUM(CASE WHEN nonpositive_item_id_flag = TRUE THEN 1 ELSE 0 END) AS nonpositive_item_ids,
    SUM(CASE WHEN nonpositive_price_flag = TRUE THEN 1 ELSE 0 END) AS nonpositive_prices,
    SUM(CASE WHEN negative_freight_flag = TRUE THEN 1 ELSE 0 END) AS negative_freight_values
FROM olist_warehouse.gold.fact_order_items;
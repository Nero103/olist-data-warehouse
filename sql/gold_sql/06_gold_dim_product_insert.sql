INSERT INTO olist_warehouse.gold.dim_products (
    product_key, 
    product_id, 
    product_category_name, 
    product_name_length, 
    product_description_length, 
    product_photos_qty, 
    product_weight_g, 
    product_length_cm, 
    product_height_cm, 
    product_width_cm,
    zero_product_weight_flag
)
SELECT SHA2(product_id, 256) AS product_key,
       product_id,
       product_category_name,
       product_name_length,
       product_description_length,
       product_photos_qty,
       product_weight_g,
       product_length_cm,
       product_height_cm,
       product_width_cm,
       zero_product_weight_flag
FROM olist_warehouse.silver.products;

-- Validate
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_key) AS unique_product_keys,
    COUNT(DISTINCT product_id) AS unique_product_ids,
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS null_product_keys,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS null_product_ids,
    SUM(CASE WHEN zero_product_weight_flag = TRUE THEN 1 ELSE 0 END) AS zero_weight_products
FROM olist_warehouse.gold.dim_products;
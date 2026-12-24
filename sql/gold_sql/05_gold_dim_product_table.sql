CREATE TABLE IF NOT EXISTS olist_warehouse.gold.dim_products (
    product_key STRING,
    product_id STRING,
    product_category_name STRING,
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g DECIMAL(10,2),
    product_length_cm DECIMAL(10,2),
    product_height_cm DECIMAL(10,2),
    product_width_cm DECIMAL(10,2),
    zero_product_weight_flag BOOLEAN
) USING DELTA;
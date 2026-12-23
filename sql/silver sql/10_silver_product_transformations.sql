INSERT INTO olist_warehouse.silver.products (
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    zero_product_weight_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
)
WITH casted_products AS (
    SELECT product_id,
        TRIM(product_category_name) AS product_category_name,
        TRY_CAST(product_name_lenght AS INT) AS product_name_length,
        TRY_CAST(product_description_lenght AS INT) AS product_description_length,
        TRY_CAST(product_photos_qty AS INT) AS product_photos_qty,
        TRY_CAST(product_weight_g AS DECIMAL(10,2)) AS product_weight_g,
        TRY_CAST(product_length_cm AS DECIMAL(10,2)) AS product_length_cm,
        TRY_CAST(product_height_cm AS DECIMAL(10,2)) AS product_height_cm,
        TRY_CAST(product_width_cm AS DECIMAL(10,2)) AS product_width_cm,
        source_file,
        source_file_modified_at,
        ingested_at,
        ingestion_batch_id
    FROM olist_warehouse.bronze.products
)
SELECT product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    CASE WHEN product_weight_g = 0 THEN TRUE ELSE FALSE END AS zero_product_weight_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM casted_products;

-- Validation
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_product_ids,
    SUM(CASE WHEN zero_product_weight_flag THEN 1 ELSE 0 END) AS zero_weight_products,
    SUM(CASE WHEN product_name_length IS NULL THEN 1 ELSE 0 END) AS missing_name_lengths,
    SUM(CASE WHEN product_description_length IS NULL THEN 1 ELSE 0 END) AS missing_description_lengths,
    SUM(CASE WHEN product_photos_qty IS NULL THEN 1 ELSE 0 END) AS missing_photo_counts,
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS missing_weights,
    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS missing_lengths,
    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS missing_heights,
    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS missing_widths
FROM olist_warehouse.silver.products;
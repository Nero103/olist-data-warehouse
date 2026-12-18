COPY INTO olist_warehouse.bronze.products
FROM (
    SELECT
        product_id,
        product_category_name,
        product_name_lenght,
        product_description_lenght,
        product_photos_qty,
        product_weight_g,
        product_length_cm,
        product_height_cm,
        product_width_cm,
        _metadata.file_path AS source_file,
        _metadata.file_modification_time
            AS source_file_modified_at,
        current_timestamp() AS ingested_at,
        'olist_products_initial_001' AS ingestion_batch_id,
        CAST(NULL AS STRING) AS _rescued_data
    FROM '/Volumes/olist_warehouse/landing/source_files/products/'
)
FILEFORMAT = CSV
VALIDATE ALL
FORMAT_OPTIONS (
    'header' = 'true',
    'inferSchema' = 'false'
);

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_products,
    COUNT(source_file) AS rows_with_source,
    COUNT(ingested_at) AS rows_with_ingestion_time,
    COUNT(ingestion_batch_id) AS rows_with_batch_id
FROM olist_warehouse.bronze.products;
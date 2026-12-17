CREATE TABLE IF NOT EXISTS olist_warehouse.bronze.order_items(
    order_id STRING,
    order_item_id STRING,
    product_id STRING,
    seller_id STRING,
    shipping_limit_date STRING,
    price STRING,
    freight_value STRING,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING,
    _rescued_data STRING
)
USING DELTA;
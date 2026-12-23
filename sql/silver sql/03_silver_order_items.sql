CREATE TABLE IF NOT EXISTS olist_warehouse.silver.order_items (
    order_id STRING,
    order_item_id INT,
    product_id STRING,
    seller_id STRING,
    shipping_limit_date TIMESTAMP,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    nonpositive_item_id_flag BOOLEAN,
    nonpositive_price_flag BOOLEAN,
    negative_freight_flag BOOLEAN,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING
) USING DELTA;

COMMENT ON TABLE olist_warehouse.silver.order_items IS 'Cleansed and standardized Olist order-item records with validated numeric attributes, data-quality flags, and ingestion metadata.';

DESCRIBE EXTENDED olist_warehouse.silver.order_items;

--Here are the tables in the current editor:
--Table name:
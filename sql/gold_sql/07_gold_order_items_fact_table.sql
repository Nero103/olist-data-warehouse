CREATE TABLE IF NOT EXISTS olist_warehouse.gold.fact_order_items (
    order_id STRING,
    order_item_id INT,
    product_key STRING,
    seller_id STRING,
    shipping_limit_date TIMESTAMP,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    nonpositive_item_id_flag BOOLEAN,
    nonpositive_price_flag BOOLEAN,
    negative_freight_flag BOOLEAN
) USING DELTA;
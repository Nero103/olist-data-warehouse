CREATE TABLE IF NOT EXISTS olist_warehouse.gold.dim_customers (
    customer_key STRING,
    customer_id STRING,
    customer_unique_id STRING,
    customer_zip_code_prefix STRING,
    customer_city STRING,
    customer_state STRING
) USING DELTA;
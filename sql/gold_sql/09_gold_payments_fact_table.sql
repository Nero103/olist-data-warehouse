CREATE TABLE IF NOT EXISTS olist_warehouse.gold.fact_payments (
    order_id STRING,
    payment_sequential INT,
    payment_type STRING,
    payment_installments INT,
    payment_value DECIMAL(10,2),
    nonpositive_sequence_flag BOOLEAN,
    negative_installments_flag BOOLEAN,
    negative_payment_value_flag BOOLEAN,
    zero_payment_value_flag BOOLEAN
) USING DELTA;
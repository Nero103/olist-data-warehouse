CREATE TABLE IF NOT EXISTS olist_warehouse.silver.payments (
    order_id STRING,
    payment_sequential INT,
    payment_type STRING,
    payment_installments INT,
    payment_value DECIMAL(10,2),
    nonpositive_sequence_flag BOOLEAN,
    negative_installments_flag BOOLEAN,
    negative_payment_value_flag BOOLEAN,
    zero_payment_value_flag BOOLEAN,
    source_file STRING,
    source_file_modified_at TIMESTAMP,
    ingested_at TIMESTAMP,
    ingestion_batch_id STRING
) USING DELTA;
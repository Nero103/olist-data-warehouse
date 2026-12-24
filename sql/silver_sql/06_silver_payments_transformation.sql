INSERT INTO olist_warehouse.silver.payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    nonpositive_sequence_flag,
    negative_installments_flag,
    negative_payment_value_flag,
    zero_payment_value_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
)
WITH casted_payments AS (
    SELECT order_id,
        TRY_CAST(payment_sequential AS INT) AS payment_sequential,
        TRIM(payment_type) AS payment_type,
        TRY_CAST(payment_installments AS INT) AS payment_installments,
        TRY_CAST(payment_value AS DECIMAL(10,2)) AS payment_value,
        source_file,
        source_file_modified_at,
        ingested_at,
        ingestion_batch_id
    FROM olist_warehouse.bronze.payments
)
SELECT order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    CASE WHEN payment_sequential <= 0 THEN TRUE ELSE FALSE END AS nonpositive_sequence_flag,
    CASE WHEN payment_installments < 0 THEN TRUE ELSE FALSE END AS negative_installments_flag,
    CASE WHEN payment_value < 0 THEN TRUE ELSE FALSE END AS negative_payment_value_flag,
    CASE WHEN payment_value = 0 THEN TRUE ELSE FALSE END AS zero_payment_value_flag,
    source_file,
    source_file_modified_at,
    ingested_at,
    ingestion_batch_id
FROM casted_payments;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, payment_sequential) AS unique_composite_keys,
    SUM(CASE WHEN nonpositive_sequence_flag THEN 1 ELSE 0 END) AS nonpositive_sequences,
    SUM(CASE WHEN negative_installments_flag THEN 1 ELSE 0 END) AS negative_installments,
    SUM(CASE WHEN negative_payment_value_flag THEN 1 ELSE 0 END) AS negative_payment_values,
    SUM(CASE WHEN zero_payment_value_flag THEN 1 ELSE 0 END) AS zero_payment_values
FROM olist_warehouse.silver.payments;
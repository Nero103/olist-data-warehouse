INSERT INTO olist_warehouse.gold.fact_payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    nonpositive_sequence_flag,
    negative_installments_flag,
    negative_payment_value_flag,
    zero_payment_value_flag
)
SELECT order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    nonpositive_sequence_flag,
    negative_installments_flag,
    negative_payment_value_flag,
    zero_payment_value_flag
FROM olist_warehouse.silver.payments;

-- Validate
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT CONCAT(order_id, '-', payment_sequential)) AS unique_payment_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_ids,
    SUM(CASE WHEN payment_sequential IS NULL THEN 1 ELSE 0 END) AS null_sequences,
    SUM(CASE WHEN nonpositive_sequence_flag = TRUE THEN 1 ELSE 0 END) AS nonpositive_sequences,
    SUM(CASE WHEN negative_installments_flag = TRUE THEN 1 ELSE 0 END) AS negative_installments,
    SUM(CASE WHEN negative_payment_value_flag = TRUE THEN 1 ELSE 0 END) AS negative_payment_values,
    SUM(CASE WHEN zero_payment_value_flag = TRUE THEN 1 ELSE 0 END) AS zero_payment_values
FROM olist_warehouse.gold.fact_payments;
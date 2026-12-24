-- Cutomers Profiling
WITH totals AS (
    SELECT COUNT(*) AS total_rows
    FROM olist_warehouse.bronze.customers
)
SELECT
    'customer_zip_code_prefix' AS column_name,
    t.total_rows,
    SUM(CASE WHEN c.customer_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS null_count,
    SUM(CASE WHEN c.customer_zip_code_prefix IS NOT NULL AND TRIM(c.customer_zip_code_prefix) = '' THEN 1 ELSE 0 END) AS blank_count,
    COUNT(DISTINCT c.customer_zip_code_prefix) AS distinct_raw_values,
    COUNT(DISTINCT NULLIF(TRIM(c.customer_zip_code_prefix), '')) AS distinct_non_blank_values,
    MIN(LENGTH(TRIM(c.customer_zip_code_prefix))) AS min_trimmed_length,
    MAX(LENGTH(TRIM(c.customer_zip_code_prefix))) AS max_trimmed_length
FROM olist_warehouse.bronze.customers AS c
CROSS JOIN totals AS t
GROUP BY t.total_rows

UNION ALL

SELECT
    'customer_city',
    t.total_rows,
    SUM(CASE WHEN c.customer_city IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN c.customer_city IS NOT NULL AND TRIM(c.customer_city) = '' THEN 1 ELSE 0 END),
    COUNT(DISTINCT c.customer_city),
    COUNT(DISTINCT NULLIF(TRIM(c.customer_city), '')),
    MIN(LENGTH(TRIM(c.customer_city))),
    MAX(LENGTH(TRIM(c.customer_city)))
FROM olist_warehouse.bronze.customers AS c
CROSS JOIN totals AS t
GROUP BY t.total_rows

UNION ALL

SELECT
    'customer_state',
    t.total_rows,
    SUM(CASE WHEN c.customer_state IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN c.customer_state IS NOT NULL AND TRIM(c.customer_state) = '' THEN 1 ELSE 0 END),
    COUNT(DISTINCT c.customer_state),
    COUNT(DISTINCT NULLIF(TRIM(c.customer_state), '')),
    MIN(LENGTH(TRIM(c.customer_state))),
    MAX(LENGTH(TRIM(c.customer_state)))
FROM olist_warehouse.bronze.customers AS c
CROSS JOIN totals AS t
GROUP BY t.total_rows;

-- Validate state code
WITH totals AS (
    SELECT COUNT(*) AS total_rows
    FROM olist_warehouse.bronze.customers
)
SELECT
    customer_state AS customer_state_raw,
    COUNT(*) AS row_count,
    ROUND(100.0 * COUNT(*) / NULLIF(t.total_rows, 0), 4) AS pct_of_total,
    CASE
        WHEN customer_state IS NULL THEN 'null'
        WHEN TRIM(customer_state) = '' THEN 'blank'
        WHEN UPPER(TRIM(customer_state)) IN (
            'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF', 'ES', 'GO',
            'MA', 'MT', 'MS', 'MG', 'PA', 'PB', 'PR', 'PE', 'PI',
            'RJ', 'RN', 'RS', 'RO', 'RR', 'SC', 'SP', 'SE', 'TO'
        )
        AND customer_state = UPPER(TRIM(customer_state)) THEN 'valid_uf'
        WHEN UPPER(TRIM(customer_state)) IN (
            'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF', 'ES', 'GO',
            'MA', 'MT', 'MS', 'MG', 'PA', 'PB', 'PR', 'PE', 'PI',
            'RJ', 'RN', 'RS', 'RO', 'RR', 'SC', 'SP', 'SE', 'TO'
        ) THEN 'casing_or_whitespace_variant'
        ELSE 'unexpected_code'
    END AS validation_status
FROM olist_warehouse.bronze.customers
CROSS JOIN totals AS t
GROUP BY customer_state, t.total_rows
ORDER BY row_count DESC, customer_state_raw;

-- ZIP prefix validation
WITH eval_results AS (
    SELECT customer_zip_code_prefix,
        REGEXP_LIKE(customer_zip_code_prefix, '^[0-9]+$') AS is_digits_only,
        TRY_CAST(customer_zip_code_prefix AS INT) AS zip_numeric_check
    FROM olist_warehouse.bronze.customers
)
SELECT COUNT(*) AS total_rows,
    COUNT_IF(is_digits_only = true) AS digits_only_count,
    COUNT_IF(customer_zip_code_prefix IS NOT NULL AND is_digits_only = false) AS non_numeric_count,
    COUNT_IF(customer_zip_code_prefix IS NULL) AS null_count,
    MIN(CASE WHEN is_digits_only THEN zip_numeric_check END) AS min_numeric_value,
    MAX(CASE WHEN is_digits_only THEN zip_numeric_check END) AS max_numeric_value
FROM eval_results;

-- Profile city
SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(customer_city IS NULL) AS null_count,
    COUNT_IF(customer_city IS NOT NULL AND TRIM(customer_city) = '') AS blank_count,
    COUNT_IF(customer_city IS NOT NULL AND customer_city <> TRIM(customer_city)) AS rows_with_outer_whitespace,
    COUNT_IF(customer_city IS NOT NULL AND customer_city <> LOWER(TRIM(customer_city))) AS rows_changed_by_trim_or_lower,
    COUNT(DISTINCT customer_city) AS distinct_raw_cities,
    COUNT(DISTINCT LOWER(TRIM(customer_city))) AS distinct_trimmed_lower_cities,
    COUNT(DISTINCT customer_city) - COUNT(DISTINCT LOWER(TRIM(customer_city))) AS distinct_count_difference
FROM olist_warehouse.bronze.customers;
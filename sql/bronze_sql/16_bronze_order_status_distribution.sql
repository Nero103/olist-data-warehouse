/* 
SUM(COUNT(*)) used to get total of set by adding the total of each grouped row. 
OVER () creates window without partitioning out the groups
*/

SELECT order_status,
    COUNT(*) AS total_rows,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 3) AS pct_of_total
FROM olist_warehouse.bronze.orders
GROUP BY order_status
ORDER BY total_rows DESC
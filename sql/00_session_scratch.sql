SELECT *
FROM olist_orders_dataset
Limit 10;

SELECT 
    order_status,
    COUNT(*) AS number_of_orders
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY number_of_orders DESC;

SELECT 
    MIN(order_purchase_timestamp) AS first_order,
    MAX(order_purchase_timestamp) AS last_order
FROM olist_orders_dataset;
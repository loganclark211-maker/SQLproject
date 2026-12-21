DROP VIEW IF EXISTS dashboard_orders;

CREATE VIEW dashboard_orders AS

WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS product_sales,
        SUM(freight_value) AS freight_total
    FROM olist_order_items_dataset
    GROUP BY order_id
)

SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    DATE(o.order_purchase_timestamp) AS order_date,
    o.order_status,
    i.item_count,
    i.product_sales,
    i.freight_total,

    JULIANDAY(o.order_delivered_customer_date)
        - JULIANDAY(o.order_purchase_timestamp)
        AS delivery_days,

    CASE
        WHEN o.order_delivered_customer_date IS NULL
          OR o.order_estimated_delivery_date IS NULL
            THEN NULL

        WHEN DATE(o.order_delivered_customer_date)
             > DATE(o.order_estimated_delivery_date)
            THEN 1

        ELSE 0
    END AS is_late

FROM olist_orders_dataset AS o

LEFT JOIN olist_customers_dataset AS c
    ON o.customer_id = c.customer_id

LEFT JOIN item_totals AS i
    ON o.order_id = i.order_id

WHERE o.order_status = 'delivered';



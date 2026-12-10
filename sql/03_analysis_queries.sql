-- Olist E-Commerce Sales Analysis (SQLite)
-- Run each query separately in DB Browser for SQLite (Execute SQL tab).
-- Revenue = sum of item price for delivered orders (freight excluded).

-- Q1. Total revenue, total orders, and average order value
SELECT
    COUNT(DISTINCT o.order_id)                              AS total_orders,
    ROUND(SUM(i.price), 2)                                  AS total_revenue,
    ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2)     AS avg_order_value
FROM olist_orders_dataset o
JOIN olist_order_items_dataset i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- Q2. Monthly revenue and month-over-month growth (window function: LAG)
WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_purchase_timestamp) AS month,
        ROUND(SUM(i.price), 2)                        AS revenue
    FROM olist_orders_dataset o
    JOIN olist_order_items_dataset i ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 1) AS growth_percent
FROM monthly
ORDER BY month;

-- Q3. Top 10 product categories by revenue (joins and aggregation)
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(*)                     AS items_sold,
    ROUND(SUM(i.price), 2)       AS revenue
FROM olist_order_items_dataset i
JOIN olist_orders_dataset o   ON i.order_id = o.order_id
JOIN olist_products_dataset p ON i.product_id = p.product_id
LEFT JOIN product_category_name_translation t
       ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- Q4. Customers and revenue by state
SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS customers,
    ROUND(SUM(i.price), 2)               AS revenue
FROM olist_customers_dataset c
JOIN olist_orders_dataset o       ON c.customer_id = o.customer_id
JOIN olist_order_items_dataset i  ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- Q5. Payment methods: usage and average payment value
SELECT
    payment_type,
    COUNT(*)                                         AS payments,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_percent,
    ROUND(AVG(payment_value), 2)                     AS avg_payment_value
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY payments DESC;

-- Q6. Repeat customers (subquery)
SELECT
    COUNT(*) AS repeat_customers,
    ROUND(100.0 * COUNT(*) /
         (SELECT COUNT(DISTINCT customer_unique_id) FROM olist_customers_dataset), 2)
         AS percent_of_all_customers
FROM (
    SELECT c.customer_unique_id
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
    HAVING COUNT(o.order_id) > 1
);

-- Q7. Delivery time and late orders (CASE statement)
SELECT
    COUNT(*) AS delivered_orders,
    ROUND(AVG(julianday(order_delivered_customer_date)
            - julianday(order_purchase_timestamp)), 1) AS avg_delivery_days,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
             THEN 1 ELSE 0 END) AS late_orders,
    ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
                           THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_percent
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- Q8. Review score for late vs on-time orders
SELECT
    CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
         THEN 'Late' ELSE 'On time' END AS delivery_status,
    COUNT(*)                         AS reviews,
    ROUND(AVG(r.review_score), 2)    AS avg_review_score
FROM olist_orders_dataset o
JOIN olist_order_reviews_dataset r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

-- Q9. Top 10 sellers by revenue, with rank inside their state (RANK)
WITH seller_revenue AS (
    SELECT
        s.seller_id,
        s.seller_state,
        ROUND(SUM(i.price), 2) AS revenue
    FROM olist_order_items_dataset i
    JOIN olist_sellers_dataset s ON i.seller_id = s.seller_id
    JOIN olist_orders_dataset o  ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id, s.seller_state
)
SELECT
    seller_id,
    seller_state,
    revenue,
    RANK() OVER (PARTITION BY seller_state ORDER BY revenue DESC) AS rank_in_state
FROM seller_revenue
ORDER BY revenue DESC
LIMIT 10;

-- Q10. Top 10 customers by total spend (CTE)
WITH customer_spend AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(i.price), 2)     AS total_spent
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o      ON c.customer_id = o.customer_id
    JOIN olist_order_items_dataset i ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_state
)
SELECT *
FROM customer_spend
ORDER BY total_spent DESC
LIMIT 10;

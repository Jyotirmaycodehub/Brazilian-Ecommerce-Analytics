
-- =====================================================
-- PROJECT: Brazilian E-Commerce Sales Analysis
-- FILE: 02_sales_analysis.sql
-- PURPOSE: Analyze revenue, products, payments and sellers
-- =====================================================


-- 1. Top 10 Product Categories by Revenue

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY 1
ORDER BY SUM(oi.price) DESC
LIMIT 10;


-- 2. Monthly Revenue Analysis

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY 1
ORDER BY 1;


-- 3. Payment Method Analysis

SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS transaction_percentage
FROM payments
GROUP BY payment_type
ORDER BY total_transactions DESC;


-- 4. Seller Performance Analysis

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY SUM(oi.price) DESC
LIMIT 10;


-- 5. Average and Median Order Value

WITH order_summary AS (
    SELECT
        order_id,
        SUM(price) AS order_revenue
    FROM order_items
    GROUP BY order_id
)
SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(order_revenue), 2) AS total_product_revenue,
    ROUND(AVG(order_revenue), 2) AS average_order_value,
    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY order_revenue)::NUMERIC,
        2
    ) AS median_order_value
FROM order_summary;

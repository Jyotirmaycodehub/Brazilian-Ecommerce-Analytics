
-- =====================================================
-- PROJECT: Brazilian E-Commerce Delivery Analysis
-- FILE: 04_delivery_analysis.sql
-- PURPOSE: Analyze delivery performance and satisfaction
-- =====================================================


-- 1. Overall Delivery Performance

SELECT
    CASE
        WHEN order_delivered_customer_date IS NULL
            THEN 'Not Delivered'
        WHEN order_delivered_customer_date >
             order_estimated_delivery_date
            THEN 'Late'
        WHEN order_delivered_customer_date <
             order_estimated_delivery_date
            THEN 'Early'
        ELSE 'On Time'
    END AS delivery_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS order_percentage
FROM orders
GROUP BY 1
ORDER BY total_orders DESC;


-- 2. Delivery Performance vs Customer Satisfaction

WITH delivery_performance AS (
    SELECT
        order_id,
        CASE
            WHEN order_delivered_customer_date IS NULL
                THEN 'Not Delivered'
            WHEN order_delivered_customer_date >
                 order_estimated_delivery_date
                THEN 'Late'
            WHEN order_delivered_customer_date <
                 order_estimated_delivery_date
                THEN 'Early'
            ELSE 'On Time'
        END AS delivery_status
    FROM orders
),
order_reviews AS (
    SELECT
        order_id,
        AVG(review_score) AS average_review_score
    FROM reviews
    GROUP BY order_id
)
SELECT
    dp.delivery_status,
    COUNT(*) AS reviewed_orders,
    ROUND(AVG(r.average_review_score), 2)
        AS average_review_score
FROM delivery_performance dp
JOIN order_reviews r
    ON dp.order_id = r.order_id
GROUP BY dp.delivery_status
ORDER BY average_review_score DESC;

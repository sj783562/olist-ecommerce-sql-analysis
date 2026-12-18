-- =====================================================
-- PROJECT: E-Commerce Sales & Business Performance Analysis
-- DATABASE: Olist Brazilian E-Commerce Dataset
-- TOOL: PostgreSQL
--
-- FILE: 07_final_insights.sql
--
-- PURPOSE:
-- Generate a consolidated summary of important business
-- performance metrics using PostgreSQL.
--
-- KEY AREAS:
-- 1. Overall Sales Performance
-- 2. Customer Performance
-- 3. Delivery Performance
-- 4. Payment Performance
-- 5. Seller Performance
-- 6. Customer Satisfaction
-- =====================================================

-- =====================================================
-- KPI 1: OVERALL SALES PERFORMANCE
-- =====================================================

SELECT
    COUNT(DISTINCT orders.order_id) AS total_orders,

    COUNT(order_items.order_item_id) AS total_items_sold,

    ROUND(SUM(order_items.price), 2) AS total_revenue,

    ROUND(
        SUM(order_items.price) /
        COUNT(DISTINCT orders.order_id),
        2
    ) AS average_order_value

FROM orders

INNER JOIN order_items
ON order_items.order_id = orders.order_id

WHERE orders.order_status NOT IN ('canceled', 'unavailable');

-- =====================================================
-- KPI 2: CUSTOMER PERFORMANCE
-- =====================================================

WITH customer_orders AS (
    SELECT
        customers.customer_unique_id,
        COUNT(DISTINCT orders.order_id) AS total_orders

    FROM orders

    INNER JOIN customers
    ON customers.customer_id = orders.customer_id

    INNER JOIN order_items
    ON order_items.order_id = orders.order_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')

    GROUP BY customers.customer_unique_id
),

customer_segments AS (
    SELECT
        customer_unique_id,
        total_orders,

        CASE
            WHEN total_orders = 1 THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS customer_type

    FROM customer_orders
)

SELECT
    COUNT(customer_unique_id) AS total_customers,

    COUNT(
        CASE WHEN customer_type = 'One-Time Customer'
        THEN 1 END
    ) AS one_time_customers,

    COUNT(
        CASE WHEN customer_type = 'Repeat Customer'
        THEN 1 END
    ) AS repeat_customers,

    ROUND(
        COUNT(
            CASE WHEN customer_type = 'Repeat Customer'
            THEN 1 END
        ) * 100.0 / COUNT(customer_unique_id),
        2
    ) AS repeat_customer_percentage

FROM customer_segments;

-- =====================================================
-- KPI 3: DELIVERY PERFORMANCE
-- =====================================================

SELECT
    COUNT(*) AS total_delivered_orders,

    COUNT(
        CASE
            WHEN orders.order_delivered_customer_date
                 <= orders.order_estimated_delivery_date
            THEN 1
        END
    ) AS on_time_orders,

    COUNT(
        CASE
            WHEN orders.order_delivered_customer_date
                 > orders.order_estimated_delivery_date
            THEN 1
        END
    ) AS late_orders,

    ROUND(
        COUNT(
            CASE
                WHEN orders.order_delivered_customer_date
                     <= orders.order_estimated_delivery_date
                THEN 1
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_delivery_percentage,

    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    orders.order_delivered_customer_date
                    - orders.order_purchase_timestamp
                )
            ) / 86400
        )::NUMERIC,
        2
    ) AS average_delivery_days

FROM orders

WHERE orders.order_status = 'delivered'
  AND orders.order_delivered_customer_date IS NOT NULL
  AND orders.order_estimated_delivery_date IS NOT NULL
  AND orders.order_purchase_timestamp IS NOT NULL;

-- =====================================================
-- KPI 4: PAYMENT PERFORMANCE
-- =====================================================

SELECT
    order_payments.payment_type,

    COUNT(*) AS total_transactions,

    COUNT(DISTINCT order_payments.order_id) AS unique_orders,

    ROUND(
        SUM(order_payments.payment_value),
        2
    ) AS total_payment_value,

    ROUND(
        AVG(order_payments.payment_value),
        2
    ) AS average_transaction_value,

    ROUND(
        SUM(order_payments.payment_value) * 100.0 /
        SUM(SUM(order_payments.payment_value)) OVER (),
        2
    ) AS payment_contribution_percentage

FROM order_payments

INNER JOIN orders
ON orders.order_id = order_payments.order_id

WHERE orders.order_status NOT IN ('canceled', 'unavailable')

GROUP BY order_payments.payment_type

ORDER BY total_payment_value DESC;

-- =====================================================
-- KPI 5: SELLER PERFORMANCE
-- =====================================================

WITH seller_metrics AS (
    SELECT
        sellers.seller_id,

        COUNT(
            CASE
                WHEN orders.order_status NOT IN ('canceled', 'unavailable')
                THEN order_items.order_item_id
            END
        ) AS total_items_sold,

        COUNT(
            DISTINCT CASE
                WHEN orders.order_status NOT IN ('canceled', 'unavailable')
                THEN orders.order_id
            END
        ) AS unique_orders,

        COALESCE(
            SUM(
                CASE
                    WHEN orders.order_status NOT IN ('canceled', 'unavailable')
                    THEN order_items.price
                    ELSE 0
                END
            ),
            0
        ) AS seller_revenue

    FROM sellers

    LEFT JOIN order_items
    ON order_items.seller_id = sellers.seller_id

    LEFT JOIN orders
    ON orders.order_id = order_items.order_id

    GROUP BY sellers.seller_id
)

SELECT
    COUNT(seller_id) AS total_sellers,

    COUNT(
        CASE WHEN seller_revenue > 0 THEN 1 END
    ) AS sellers_with_sales,

    COUNT(
        CASE WHEN seller_revenue = 0 THEN 1 END
    ) AS sellers_without_sales,

    ROUND(SUM(seller_revenue), 2) AS total_seller_revenue,

    ROUND(SUM(seller_revenue) / COUNT(seller_id), 2) AS average_revenue_per_seller

FROM seller_metrics;

-- =====================================================
-- KPI 6: CUSTOMER SATISFACTION
-- =====================================================

SELECT
    COUNT(*) AS total_reviews,

    ROUND(AVG(review_score), 2) AS average_review_score,

    COUNT(
        CASE WHEN review_score = 5 THEN 1 END
    ) AS five_star_reviews,

    COUNT(
        CASE WHEN review_score = 1 THEN 1 END
    ) AS one_star_reviews,

    ROUND(
        COUNT(CASE WHEN review_score <= 2 THEN 1 END) * 100.0
        / COUNT(*),
        2
    ) AS negative_review_percentage

FROM order_reviews;
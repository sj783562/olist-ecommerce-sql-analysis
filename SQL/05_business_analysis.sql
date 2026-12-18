-- =====================================================
-- Q1: Overall Business Performance
-- Objective: Calculate key business performance KPIs
-- =====================================================

SELECT
    -- Order KPIs
    (SELECT COUNT(DISTINCT order_id)
     FROM orders) AS total_orders,

    (SELECT COUNT(*)
     FROM orders
     WHERE order_status = 'delivered') AS delivered_orders,

    (SELECT COUNT(*)
     FROM orders
     WHERE order_status = 'canceled') AS canceled_orders,

    -- Customer KPI
    (SELECT COUNT(DISTINCT customer_unique_id)
     FROM customers) AS total_customers,

    -- Seller KPI
    (SELECT COUNT(*)
     FROM sellers) AS total_sellers,

    -- Product KPI
    (SELECT COUNT(*)
     FROM products) AS total_products,

    -- Revenue KPI
    (SELECT SUM(price)
     FROM order_items) AS total_product_revenue;

-- =====================================================
-- Q2: Monthly Revenue Trend
-- Objective: Analyze monthly revenue, AOV, and month-over-month growth
-- =====================================================

WITH monthly_revenue AS(
    SELECT
        date_trunc('month',orders.order_purchase_timestamp) AS month,
        SUM(order_items.price) AS monthly_revenue,
        COUNT(DISTINCT orders.order_id) AS total_orders

    FROM orders

    INNER JOIN order_items 
    ON order_items.order_id = orders.order_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')

    GROUP BY
        date_trunc('month',orders.order_purchase_timestamp)
)

SELECT 
    * ,
    ROUND((monthly_revenue / total_orders) ,2) AS average_order_value,
    LAG(monthly_revenue) OVER(
        ORDER BY month
    ) AS previous_month_revenue,

    ROUND(
        ((monthly_revenue - LAG(monthly_revenue) OVER(ORDER BY month))
        / LAG(monthly_revenue) OVER(ORDER BY month) * 100),2
    ) AS mom_growth_pct

FROM monthly_revenue

ORDER BY month;

-- =====================================================
-- Q3: Product Category Performance
-- Objective: Identify top-performing product categories
-- =====================================================

WITH category_revenue AS (
    SELECT
        COALESCE(category_translation.product_category_name_english,'Unknown') AS category,
        SUM(order_items.price) AS total_revenue,
        COUNT(*) AS items_sold,
        COUNT(DISTINCT orders.order_id) AS unique_orders,
        ROUND(AVG(order_items.price),2) AS avg_selling_price

    FROM orders

    INNER JOIN order_items 
    ON order_items.order_id = orders.order_id

    INNER JOIN products 
    ON products.product_id = order_items.product_id

    LEFT JOIN category_translation
    ON products.product_category_name = category_translation.product_category_name

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')

    GROUP BY COALESCE(category_translation.product_category_name_english,'Unknown')
)

SELECT 
    *,
    ROUND(
        (total_revenue / SUM(total_revenue) OVER()) * 100,2
    ) AS revenue_contribution_pct

FROM category_revenue

ORDER BY total_revenue DESC;

-- =====================================================
-- Q4: Customer Purchase Behaviour
-- Objective: Analyze repeat purchases, customer segments,
--            and revenue contribution by customer type
-- =====================================================

WITH eligible_orders AS(
    SELECT
        customers.customer_unique_id,
        orders.order_id

    FROM orders

    INNER JOIN customers 
    ON customers.customer_id = orders.customer_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
),

customer_segment AS(
    SELECT
        eligible_orders.customer_unique_id AS customers, 
        COUNT(DISTINCT eligible_orders.order_id) AS eligible_orders,
        SUM(order_items.price) AS revenue,
        CASE 
            WHEN COUNT(DISTINCT eligible_orders.order_id) = 1 THEN 'one_time'
            WHEN COUNT(DISTINCT eligible_orders.order_id) > 1 THEN 'repeat'
        END AS customer_segment

    FROM eligible_orders 

    INNER JOIN order_items 
    ON eligible_orders.order_id = order_items.order_id

    GROUP BY 
        eligible_orders.customer_unique_id
)

SELECT 
    COUNT(DISTINCT customers) AS total_unique_customers,
    COUNT(DISTINCT
        CASE
            WHEN customer_segment = 'one_time' 
            THEN customers
        END
    ) AS one_time_customers,

    COUNT(DISTINCT
        CASE
            WHEN customer_segment = 'repeat' 
            THEN customers
        END
    ) AS repeat_customers,

    SUM(
        CASE
            WHEN customer_segment = 'one_time' 
            THEN revenue
        END
    ) AS one_time_customers_revenue,

    SUM(
        CASE
            WHEN customer_segment = 'repeat' 
            THEN revenue
        END
    ) AS repeat_customers_revenue,

    ROUND(AVG(
        CASE
            WHEN customer_segment = 'one_time' 
            THEN revenue
        END
    ),2) AS avg_one_time_customers_revenue,

    ROUND(AVG(
        CASE
            WHEN customer_segment = 'repeat' 
            THEN revenue
        END
    ),2) AS avg_repeat_customers_revenue,

    ROUND((COUNT(DISTINCT
            CASE
                WHEN customer_segment = 'repeat' 
                THEN customers
            END)::NUMERIC / COUNT(DISTINCT customers)::NUMERIC * 100)
    ,2) AS repeat_customer_pct

FROM customer_segment;

-- =====================================================
-- Q5: Seller Performance Analysis
-- Objective: Evaluate seller performance based on
--            revenue, sales volume, order value,
--            revenue contribution, and seller ranking.
-- =====================================================

WITH eligible_order_items AS(
    SELECT
        order_items.order_id,
        order_items.seller_id,
        order_items.order_item_id,
        order_items.price

    FROM order_items

    INNER JOIN orders 
    ON orders.order_id = order_items.order_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
),

seller_performance AS(
    SELECT
        sellers.seller_id,
        sellers.seller_state,
        sellers.seller_city,
        COAlESCE(SUM(eligible_order_items.price),0) AS seller_revenue,
        COUNT(eligible_order_items.order_item_id) AS total_items_sold,
        COUNT(DISTINCT eligible_order_items.order_id) AS unique_orders,
        ROUND(AVG(eligible_order_items.price),2) AS avg_selling_price

    FROM sellers

    LEFT JOIN eligible_order_items
    ON sellers.seller_id = eligible_order_items.seller_id

    GROUP BY
        sellers.seller_id,
        sellers.seller_state,
        sellers.seller_city
)

SELECT 
    * ,
    ROUND(
        (seller_revenue / NULLIF(unique_orders,0))
    ,2) AS avg_revenue_per_order,

    ROUND(
        (seller_revenue / SUM(seller_revenue) OVER()) * 100
    ,2) AS revenue_contribution_pct,

    DENSE_RANK() OVER(
        ORDER BY seller_revenue DESC
    ) AS seller_rank

FROM seller_performance

ORDER BY seller_revenue DESC;

-- =====================================================
-- Q6: Payment Analysis
-- Objective: Analyze payment methods, transaction values,
--            and customer installment behaviour
-- =====================================================


-- =====================================================
-- Q6.1 - Q6.5: Payment Method Performance
-- =====================================================

WITH eligible_payments AS (
    SELECT
        order_payments.order_id,
        order_payments.payment_type,
        order_payments.payment_sequential,
        order_payments.payment_installments,
        order_payments.payment_value

    FROM order_payments

    INNER JOIN orders
    ON orders.order_id = order_payments.order_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
),

payment_method_performance AS (
    SELECT
        payment_type,
        SUM(payment_value) AS total_payment_value,
        COUNT(DISTINCT order_id) AS unique_orders,
        COUNT(*) AS total_transactions

    FROM eligible_payments

    GROUP BY payment_type
)

SELECT
    *,
    ROUND(
        total_payment_value / total_transactions,
        2
    ) AS avg_payment_per_transaction,

    ROUND(
        total_payment_value /
        SUM(total_payment_value) OVER() * 100,
        2
    ) AS contribution_pct

FROM payment_method_performance
ORDER BY total_payment_value DESC;


-- =====================================================
-- Q6.6: Average Installments by Payment Method
-- =====================================================

WITH eligible_payments AS (
    SELECT
        order_payments.order_id,
        order_payments.payment_type,
        order_payments.payment_installments

    FROM order_payments

    INNER JOIN orders
    ON orders.order_id = order_payments.order_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
)

SELECT
    payment_type,
    ROUND(AVG(payment_installments), 2) AS avg_installments

FROM eligible_payments

GROUP BY payment_type
ORDER BY avg_installments DESC;


-- =====================================================
-- Q6.7: Order Distribution by Installment Group
-- =====================================================

WITH eligible_payments AS (
    SELECT
        order_payments.order_id,
        order_payments.payment_installments

    FROM order_payments

    INNER JOIN orders
    ON orders.order_id = order_payments.order_id

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')
),

order_installments AS (
    SELECT
        order_id,
        MAX(payment_installments) AS installments

    FROM eligible_payments

    GROUP BY order_id
),

installment_distribution AS (
    SELECT
        order_id,

        CASE
            WHEN installments = 0 THEN 'Invalid/Zero'
            WHEN installments = 1 THEN 'Single-payment'
            WHEN installments BETWEEN 2 AND 3 THEN 'Short-Term'
            WHEN installments BETWEEN 4 AND 6 THEN 'Medium-Term'
            WHEN installments BETWEEN 7 AND 12 THEN 'Long-Term'
            WHEN installments > 12 THEN 'Extended-Term'
        END AS installment_group

    FROM order_installments
)

SELECT
    installment_group,
    COUNT(DISTINCT order_id) AS unique_orders

FROM installment_distribution

GROUP BY installment_group
ORDER BY
    CASE installment_group
        WHEN 'Invalid/Zero' THEN 1
        WHEN 'Single-payment' THEN 2
        WHEN 'Short-Term' THEN 3
        WHEN 'Medium-Term' THEN 4
        WHEN 'Long-Term' THEN 5
        WHEN 'Extended-Term' THEN 6
    END;


-- =====================================================
-- Q7: Delivery & Logistics Analysis
-- Objective: Analyze delivery performance, shipping costs,
--            and order fulfilment efficiency
-- =====================================================

-- =====================================================
-- Q7.1: Average Delivery Time
-- Objective: Calculate the average time taken to deliver
--            orders from purchase to customer delivery
-- =====================================================

SELECT
    ROUND(
        AVG(EXTRACT(EPOCH FROM (
            order_delivered_customer_date - order_purchase_timestamp
        )) / 86400.0),
        2
    ) AS average_delivery_days

FROM orders

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- =====================================================
-- Q7.2: On-time vs Late Delivery
-- Objective: Measure delivery reliability by comparing
--            actual delivery dates with estimated dates
-- =====================================================

WITH delivered_orders AS (
    SELECT
        order_id,
        order_delivered_customer_date,
        order_estimated_delivery_date

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    COUNT(*) AS total_delivered_orders,

    SUM(CASE
            WHEN order_delivered_customer_date <= order_estimated_delivery_date
            THEN 1 ELSE 0
        END) AS on_time_orders,

    SUM(CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 1 ELSE 0
        END) AS late_orders,

    ROUND(
        100.0 * SUM(CASE
                        WHEN order_delivered_customer_date <= order_estimated_delivery_date
                        THEN 1 ELSE 0
                    END) / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_pct,

    ROUND(
        100.0 * SUM(CASE
                        WHEN order_delivered_customer_date > order_estimated_delivery_date
                        THEN 1 ELSE 0
                    END) / NULLIF(COUNT(*), 0),
        2
    ) AS late_pct

FROM delivered_orders;

-- =====================================================
-- Q7.3: State-wise Delivery Performance
-- Objective: Compare average delivery times across
--            customer states and rank states by performance
-- =====================================================

WITH order_delivery_times AS (
    SELECT
        c.customer_state,
        EXTRACT(EPOCH FROM (
            o.order_delivered_customer_date - o.order_purchase_timestamp
        )) / 86400.0 AS delivery_days

    FROM orders AS o
    
    JOIN customers AS c
    ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
),
state_delivery_performance AS (
    SELECT
        customer_state,
        COUNT(*) AS total_delivered_orders,
        AVG(delivery_days) AS avg_delivery_days,
        MIN(delivery_days) AS min_delivery_days,
        MAX(delivery_days) AS max_delivery_days

    FROM order_delivery_times

    GROUP BY customer_state
)
SELECT
    customer_state,
    total_delivered_orders,
    ROUND(avg_delivery_days, 2) AS avg_delivery_days,
    ROUND(min_delivery_days, 2) AS min_delivery_days,
    ROUND(max_delivery_days, 2) AS max_delivery_days,
    DENSE_RANK() OVER (ORDER BY avg_delivery_days DESC) AS delivery_rank

FROM state_delivery_performance

ORDER BY delivery_rank, customer_state;

-- =====================================================
-- Q7.4: Actual vs Estimated Delivery Performance
-- Objective: Compare actual delivery duration with
--            estimated delivery duration and identify
--            early, on-time, and late deliveries
-- =====================================================

WITH delivered_order_performance AS (
    SELECT
        order_id,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        EXTRACT(EPOCH FROM (
            order_estimated_delivery_date - order_purchase_timestamp
        )) / 86400.0 AS estimated_days,

        EXTRACT(EPOCH FROM (
            order_delivered_customer_date - order_purchase_timestamp
        )) / 86400.0 AS actual_days,

        EXTRACT(EPOCH FROM (
            order_delivered_customer_date - order_estimated_delivery_date
        )) / 86400.0 AS difference_days

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(estimated_days), 2) AS avg_estimated_days,
    ROUND(AVG(actual_days), 2) AS avg_actual_days,
    ROUND(AVG(difference_days), 2) AS avg_difference_days,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date < order_estimated_delivery_date
    ) AS early_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date = order_estimated_delivery_date
    ) AS on_time_orders,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_orders
    
FROM delivered_order_performance;

-- =====================================================
-- Q7.5: Freight Cost Analysis by Customer State
-- Objective: Analyze shipping costs across customer states,
--            including average freight per item and order
-- =====================================================

WITH order_freight AS (
    SELECT
        o.order_id,
        c.customer_state,
        COUNT(oi.order_id) AS items_shipped,
        SUM(oi.freight_value) AS order_freight
        
    FROM orders AS o
    JOIN customers AS c
    ON c.customer_id = o.customer_id

    JOIN order_items AS oi
    ON oi.order_id = o.order_id

    WHERE o.order_status NOT IN ('canceled', 'unavailable')

    GROUP BY
        o.order_id,
        c.customer_state
),
state_freight AS (
    SELECT
        customer_state,
        SUM(order_freight) AS total_freight,
        SUM(items_shipped) AS items_shipped,
        COUNT(DISTINCT order_id) AS unique_orders,
        SUM(order_freight) / NULLIF(SUM(items_shipped), 0) AS avg_freight_per_item,
        AVG(order_freight) AS avg_freight_per_order

    FROM order_freight

    GROUP BY customer_state
)
SELECT
    customer_state,
    ROUND(total_freight, 2) AS total_freight,
    items_shipped,
    unique_orders,
    ROUND(avg_freight_per_item, 2) AS avg_freight_per_item,
    ROUND(avg_freight_per_order, 2) AS avg_freight_per_order,
    DENSE_RANK() OVER (ORDER BY avg_freight_per_order DESC) AS freight_rank

FROM state_freight

ORDER BY 
    freight_rank, 
    customer_state;

-- =====================================================
-- Q7.6: Delivery Delay Analysis
-- Objective: Identify the most delayed orders and
--            measure the severity of delivery delays
-- =====================================================

WITH late_deliveries AS (
    SELECT
        order_id,
        order_purchase_timestamp AS purchase_date,
        order_estimated_delivery_date AS estimated_date,
        order_delivered_customer_date AS actual_date,
        EXTRACT(EPOCH FROM (
            order_delivered_customer_date - order_estimated_delivery_date
        )) / 86400.0 AS delay_days

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_delivered_customer_date > order_estimated_delivery_date
),

ranked_deliveries AS (
    SELECT
        order_id,
        purchase_date,
        estimated_date,
        actual_date,
        delay_days,
        DENSE_RANK() OVER (ORDER BY delay_days DESC) AS delay_rank

    FROM late_deliveries
)
SELECT
    order_id,
    purchase_date,
    estimated_date,
    actual_date,
    ROUND(delay_days, 2) AS delay_days,
    delay_rank

FROM ranked_deliveries

ORDER BY 
    delay_days DESC, 
    order_id

LIMIT 20;

-- =====================================================
-- Q8.1: Overall Customer Satisfaction
-- Objective: Analyze the overall review score distribution,
--            average customer rating, and most common score
-- =====================================================

WITH reviews_with_metrics AS (
    SELECT
        review_score,
        COUNT(*) OVER () AS total_reviews,
        AVG(review_score) OVER () AS avg_review_score

    FROM order_reviews
),
score_counts AS (
    SELECT
        review_score,
        COUNT(*) AS score_count,
        MAX(total_reviews) AS total_reviews,
        MAX(avg_review_score) AS avg_review_score

    FROM reviews_with_metrics

    WHERE review_score IS NOT NULL
    
    GROUP BY review_score
),
ranked_scores AS (
    SELECT
        review_score,
        score_count,
        total_reviews,
        avg_review_score,
        DENSE_RANK() OVER (ORDER BY score_count DESC) AS score_frequency_rank
    
    FROM score_counts
)
SELECT
    total_reviews,
    ROUND(avg_review_score::numeric, 2) AS avg_review_score,
    review_score,
    score_count,
    ROUND(100.0 * score_count / NULLIF(total_reviews, 0), 2) AS score_pct,
    CASE
        WHEN score_frequency_rank = 1 THEN review_score
    END AS most_common_score

FROM ranked_scores

ORDER BY review_score DESC;

-- =====================================================
-- Q8.2: Product Category Review Analysis
-- Objective: Compare customer satisfaction across product
--            categories using review scores and rankings
-- =====================================================

WITH delivered_orders AS (
    SELECT order_id

    FROM orders

    WHERE order_status = 'delivered'
),
order_categories AS (
    SELECT DISTINCT
        oi.order_id,
        COALESCE(ct.product_category_name_english, 'Unknown') AS category
    
    FROM order_items AS oi
    
    JOIN delivered_orders AS d
    ON d.order_id = oi.order_id
    
    LEFT JOIN products AS p
    ON p.product_id = oi.product_id
    
    LEFT JOIN category_translation AS ct
    ON ct.product_category_name = p.product_category_name
),
category_reviews AS (
    SELECT
        r.review_id,
        r.order_id,
        oc.category,
        r.review_score
    
    FROM order_reviews AS r
    
    JOIN order_categories AS oc
    ON oc.order_id = r.order_id
),
category_metrics AS (
    SELECT
        category,
        COUNT(DISTINCT (review_id, order_id)) AS total_reviews,
        AVG(review_score) AS avg_review_score,
        SUM(CASE WHEN review_score = 5 THEN 1 ELSE 0 END) AS five_star_reviews,
        SUM(CASE WHEN review_score = 1 THEN 1 ELSE 0 END) AS one_star_reviews,
        ROUND(
            100.0 * SUM(CASE WHEN review_score = 5 THEN 1 ELSE 0 END)
            / NULLIF(COUNT(DISTINCT (review_id, order_id)), 0),
            2
        ) AS five_star_pct,
        
        ROUND(
            100.0 * SUM(CASE WHEN review_score = 1 THEN 1 ELSE 0 END)
            / NULLIF(COUNT(DISTINCT (review_id, order_id)), 0),
            2
        ) AS one_star_pct
    
    FROM category_reviews
    
    GROUP BY category
)
SELECT
    category,
    total_reviews,
    ROUND(avg_review_score::numeric, 2) AS avg_review_score,
    five_star_reviews,
    one_star_reviews,
    five_star_pct,
    one_star_pct,
    DENSE_RANK() OVER (ORDER BY avg_review_score DESC) AS category_rank

FROM category_metrics

ORDER BY 
    category_rank, 
    category;

-- =====================================================
-- Q8.3: Delivery Performance vs Customer Satisfaction
-- Objective: Evaluate the relationship between delivery
--            performance and customer review scores
-- =====================================================

WITH classified_orders AS (
    SELECT
        order_id,
        CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN 'Late'
            WHEN order_delivered_customer_date <= order_estimated_delivery_date
                THEN 'On-time/Early'
        END AS delivery_category
    
    FROM orders
    
    WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
),
reviewed_orders AS (
    SELECT
        r.review_id,
        r.order_id,
        r.review_score,
        co.delivery_category

    FROM order_reviews AS r

    JOIN classified_orders AS co
    ON co.order_id = r.order_id
)
SELECT
    delivery_category,
    COUNT(*) AS total_review_records,
    COUNT(DISTINCT order_id) AS unique_reviewed_orders,
    ROUND(AVG(review_score)::numeric, 2) AS avg_review_score,
    COUNT(*) FILTER (WHERE review_score = 1) AS one_star_reviews,
    COUNT(*) FILTER (WHERE review_score = 5) AS five_star_reviews,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score = 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS one_star_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score = 5)
        / NULLIF(COUNT(*), 0),
        2
    ) AS five_star_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (1, 2))
        / NULLIF(COUNT(*), 0),
        2
    ) AS negative_review_pct

FROM reviewed_orders

GROUP BY delivery_category

ORDER BY delivery_category;

-- =====================================================
-- Q8.4: Customer Review Trends Over Time
-- Objective: Analyze monthly customer satisfaction,
--            review distribution, and changes in ratings
-- =====================================================

WITH monthly_reviews AS (
    SELECT
        DATE_TRUNC('month', review_creation_date) AS review_month,
        COUNT(*) AS total_reviews,
        AVG(review_score) AS avg_review_score,
        COUNT(*) FILTER (WHERE review_score = 1) AS one_star_reviews,
        COUNT(*) FILTER (WHERE review_score = 5) AS five_star_reviews,
        ROUND(
            100.0 * COUNT(*) FILTER (WHERE review_score IN (1, 2))
            / NULLIF(COUNT(*), 0),
            2
        ) AS negative_review_pct

    FROM order_reviews

    GROUP BY DATE_TRUNC('month', review_creation_date)
),
monthly_trends AS (
    SELECT
        *,
        LAG(avg_review_score) OVER (ORDER BY review_month) AS previous_month_avg
    
    FROM monthly_reviews
)
SELECT
    TO_CHAR(review_month, 'YYYY-MM') AS review_month,
    total_reviews,
    ROUND(avg_review_score::numeric, 2) AS avg_review_score,
    one_star_reviews,
    five_star_reviews,
    negative_review_pct,
    ROUND(previous_month_avg::numeric, 2) AS previous_month_avg,
    ROUND((avg_review_score - previous_month_avg)::numeric, 2) AS mom_score_change

FROM monthly_trends

ORDER BY review_month;

-- =====================================================
-- Q9: Revenue Concentration & Pareto Analysis
-- Objective: Measure customer revenue concentration and
--            identify the customer share generating
--            50%, 80%, and 90% of total revenue
-- =====================================================

WITH eligible_orders AS (
    SELECT
        orders.order_id,
        orders.customer_id

    FROM orders

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')

    AND EXISTS (
        SELECT 1
        FROM order_items
        WHERE order_items.order_id = orders.order_id
    )
),

customer_revenue AS (
    SELECT
        customers.customer_unique_id,
        SUM(order_items.price) AS total_revenue

    FROM eligible_orders

    INNER JOIN customers
        ON customers.customer_id = eligible_orders.customer_id

    INNER JOIN order_items
        ON order_items.order_id = eligible_orders.order_id

    GROUP BY customers.customer_unique_id
),

ranked_customers AS (
    SELECT
        customer_unique_id,
        total_revenue,

        ROW_NUMBER() OVER (
            ORDER BY total_revenue DESC, customer_unique_id
        ) AS customer_rank,

        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC, customer_unique_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue

    FROM customer_revenue
)

SELECT
    customer_unique_id,
    total_revenue,
    customer_rank,
    cumulative_revenue,

    ROUND(
        cumulative_revenue * 100.0 /
        SUM(total_revenue) OVER (),
        2
    ) AS cumulative_revenue_percentage

FROM ranked_customers

ORDER BY customer_rank;

-- =====================================================
-- Q10: Order Basket Analysis
-- Objective: Analyse order basket sizes, item quantities,
--            revenue contribution, and average order value.
-- =====================================================

WITH eligible_orders AS (
    SELECT
        orders.order_id

    FROM orders

    WHERE orders.order_status NOT IN ('canceled', 'unavailable')

    AND EXISTS (
        SELECT 1
        FROM order_items
        WHERE order_items.order_id = orders.order_id
    )
),

order_baskets AS (
    SELECT
        eligible_orders.order_id,

        COUNT(order_items.order_item_id) AS total_items,

        COUNT(DISTINCT order_items.product_id) AS distinct_products,

        SUM(order_items.price) AS order_revenue

    FROM eligible_orders

    INNER JOIN order_items
    ON order_items.order_id = eligible_orders.order_id

    GROUP BY eligible_orders.order_id
),

basket_segments AS (
    SELECT
        order_id,
        total_items,
        distinct_products,
        order_revenue,

        CASE
            WHEN total_items = 1 THEN 'Single Item'
            WHEN total_items BETWEEN 2 AND 3 THEN 'Small Basket'
            ELSE 'Large Basket'
        END AS basket_segment

    FROM order_baskets
)

SELECT
    basket_segment,

    COUNT(order_id) AS total_orders,

    SUM(total_items) AS total_items_sold,

    ROUND(AVG(total_items), 2) AS avg_items_per_order,

    ROUND(AVG(distinct_products), 2) AS avg_distinct_products,

    ROUND(SUM(order_revenue), 2) AS total_revenue,

    ROUND(AVG(order_revenue), 2) AS avg_order_value,

    ROUND(
        COUNT(order_id) * 100.0 /
        SUM(COUNT(order_id)) OVER (),
        2
    ) AS order_percentage,

    ROUND(
        SUM(order_revenue) * 100.0 /
        SUM(SUM(order_revenue)) OVER (),
        2
    ) AS revenue_percentage

FROM basket_segments

GROUP BY basket_segment

ORDER BY total_revenue DESC;

-- =====================================================
-- Q11: Product Sales Performance & Pricing Analysis
-- Objective: Analyse product-level revenue, sales volume,
--            pricing, rankings, and performance segments.
-- =====================================================

WITH product_level_analysis AS(
    SELECT
        p.product_id,
        COALESCE(ct.product_category_name_english, 'Unknown') AS category,
        SUM(oi.price) AS revenue,
        COUNT(*) AS units_sold,
        COUNT(DISTINCT o.order_id) AS unique_orders

    FROM orders o

    INNER JOIN order_items oi
    ON o.order_id = oi.order_id

    INNER JOIN products p
    on p.product_id = oi.product_id

    LEFT JOIN category_translation ct
    ON ct.product_category_name = p.product_category_name

    WHERE o.order_status NOT IN('canceled', 'unavailable')

    GROUP BY
        p.product_id,
        ct.product_category_name_english
),

threshold_values AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY revenue) AS median_revenue,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY units_sold) AS volume_p75

    FROM product_level_analysis
),

product_with_thresholds AS (
    SELECT
        pla.*,
        (SELECT median_revenue FROM threshold_values) AS median_revenue,
        (SELECT volume_p75 FROM threshold_values) AS volume_p75

    FROM product_level_analysis AS pla
)

SELECT 
    pwm.product_id,
    pwm.category,
    pwm.revenue,
    pwm.units_sold,
    pwm.unique_orders,
    ROUND((revenue / units_sold),2) AS avg_selling_price,
    ROUND(
        (revenue::NUMERIC / SUM(revenue) OVER()::NUMERIC) * 100
        ,2
    ) AS revenue_contribution_pct,

    DENSE_RANK() OVER(
        ORDER BY revenue DESC
    ) AS revenue_rank,

    DENSE_RANK() OVER(
        ORDER BY units_sold DESC
    ) AS volume_rank,

    CASE
        WHEN revenue > median_revenue AND units_sold > volume_p75
        THEN 'High Revenue - High Volume'

        WHEN revenue > median_revenue AND units_sold < volume_p75
        THEN 'High Revenue - Low Volume'

        WHEN revenue < median_revenue AND units_sold > volume_p75
        THEN 'Low Revenue - High Volume'

        WHEN revenue < median_revenue AND units_sold < volume_p75
        THEN 'Low Revenue - Low Volume'

        ELSE 'Threshold Boundary'

    END AS performance_segment

FROM product_with_thresholds AS pwm;

-- =====================================================
-- Q12 - RFM Customer Segmentation
-- Objective: Segment customers using Recency,
--            Frequency, and Monetary value.
-- =====================================================

WITH eligible_customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp::DATE AS purchase_date

    FROM orders AS o

    INNER JOIN customers AS c
    ON c.customer_id = o.customer_id

    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp IS NOT NULL
      AND c.customer_unique_id IS NOT NULL
      AND EXISTS (
          SELECT 1
          FROM order_items AS oi
          WHERE oi.order_id = o.order_id
      )
),

reference_date AS (
    SELECT MAX(purchase_date) AS latest_purchase_date
    FROM eligible_customer_orders
),

customer_rfm AS (
    SELECT
        eco.customer_unique_id,
        MAX(eco.purchase_date) AS last_purchase_date,
        (
            SELECT latest_purchase_date
            FROM reference_date
        ) - MAX(eco.purchase_date) AS recency_days,
        COUNT(DISTINCT eco.order_id) AS frequency,
        COALESCE(SUM(oi.price), 0) AS monetary

    FROM eligible_customer_orders AS eco

    LEFT JOIN order_items AS oi
    ON oi.order_id = eco.order_id

    GROUP BY eco.customer_unique_id
),

rfm_with_average AS (
    SELECT
        customer_unique_id,
        last_purchase_date,
        recency_days,
        frequency,
        monetary,
        monetary / frequency AS average_order_value

    FROM customer_rfm
),

recency_buckets AS (
    SELECT
        recency_days,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS recency_score

    FROM (
        SELECT DISTINCT recency_days
        FROM rfm_with_average
    ) AS distinct_recency
),

frequency_buckets AS (
    SELECT
        frequency,
        NTILE(5) OVER (ORDER BY frequency) AS frequency_score

    FROM (
        SELECT DISTINCT frequency
        FROM rfm_with_average
    ) AS distinct_frequency
),

monetary_buckets AS (
    SELECT
        monetary,
        NTILE(5) OVER (ORDER BY monetary) AS monetary_score

    FROM (
        SELECT DISTINCT monetary
        FROM rfm_with_average
    ) AS distinct_monetary
)

SELECT
    rwa.customer_unique_id,
    rwa.last_purchase_date,
    rwa.recency_days,
    rwa.frequency,
    rwa.monetary,
    ROUND(rwa.average_order_value, 2) AS average_order_value,
    rb.recency_score,
    fb.frequency_score,
    mb.monetary_score,
    CONCAT(
        rb.recency_score,
        fb.frequency_score,
        mb.monetary_score
    ) AS rfm_score

FROM rfm_with_average AS rwa

INNER JOIN recency_buckets AS rb
ON rb.recency_days = rwa.recency_days

INNER JOIN frequency_buckets AS fb
ON fb.frequency = rwa.frequency

INNER JOIN monetary_buckets AS mb
ON mb.monetary = rwa.monetary

ORDER BY
    rfm_score DESC,
    rwa.customer_unique_id;

-- =====================================================
-- Q13: Monthly Customer Cohort Retention Analysis
-- Objective: Analyse monthly customer retention based
--            on customers' first eligible purchase month.
-- =====================================================

WITH eligible_customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
            AS purchase_month

    FROM orders AS o

    INNER JOIN customers AS c
    ON c.customer_id = o.customer_id

    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp IS NOT NULL
      AND c.customer_unique_id IS NOT NULL
      AND EXISTS (
          SELECT 1
          FROM order_items AS oi
          WHERE oi.order_id = o.order_id
      )
),

customer_cohorts AS (
    SELECT
        customer_unique_id,
        MIN(purchase_month) AS cohort_month

    FROM eligible_customer_orders

    GROUP BY customer_unique_id
),

cohort_activity AS (
    SELECT
        cc.customer_unique_id,
        cc.cohort_month,
        eco.purchase_month AS activity_month

    FROM eligible_customer_orders AS eco

    INNER JOIN customer_cohorts AS cc
    ON cc.customer_unique_id = eco.customer_unique_id
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS cohort_size

    FROM customer_cohorts

    GROUP BY cohort_month
),

monthly_activity AS (
    SELECT
        cohort_month,
        activity_month,
        COUNT(DISTINCT customer_unique_id) AS active_customers

    FROM cohort_activity

    GROUP BY
        cohort_month,
        activity_month
)

SELECT
    ma.cohort_month,
    ma.activity_month,

    (
        (EXTRACT(YEAR FROM ma.activity_month) * 12
         + EXTRACT(MONTH FROM ma.activity_month))
        -
        (EXTRACT(YEAR FROM ma.cohort_month) * 12
         + EXTRACT(MONTH FROM ma.cohort_month))
    )::INTEGER AS cohort_index,

    cs.cohort_size,
    ma.active_customers,

    ROUND(
        100.0 * ma.active_customers / cs.cohort_size,
        2
    ) AS retention_percentage

FROM monthly_activity AS ma

INNER JOIN cohort_sizes AS cs
ON cs.cohort_month = ma.cohort_month

ORDER BY
    ma.cohort_month,
    cohort_index;

-- =====================================================
-- Q14 - Historical Customer Value Analysis
-- Objective: Measure historical customer revenue,
--            purchasing history, and revenue segments.
-- =====================================================

WITH eligible_customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp::DATE AS purchase_date

    FROM orders AS o

    INNER JOIN customers AS c
    ON c.customer_id = o.customer_id

    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp IS NOT NULL
      AND c.customer_unique_id IS NOT NULL
      AND EXISTS (
          SELECT 1
          FROM order_items AS oi
          WHERE oi.order_id = o.order_id
      )
),

customer_clv AS (
    SELECT
        eco.customer_unique_id,
        MIN(eco.purchase_date) AS first_purchase_date,
        MAX(eco.purchase_date) AS last_purchase_date,
        MAX(eco.purchase_date) - MIN(eco.purchase_date)
            AS customer_lifetime_days,
        COUNT(DISTINCT eco.order_id) AS lifetime_orders,
        SUM(oi.price) AS lifetime_revenue

    FROM eligible_customer_orders AS eco

    INNER JOIN order_items AS oi
    ON oi.order_id = eco.order_id

    GROUP BY eco.customer_unique_id
),

customer_metrics AS (
    SELECT
        customer_unique_id,
        first_purchase_date,
        last_purchase_date,
        customer_lifetime_days,
        lifetime_orders,
        lifetime_revenue,
        lifetime_revenue / lifetime_orders AS average_order_value,
        100.0 * lifetime_revenue
            / SUM(lifetime_revenue) OVER () AS revenue_contribution_pct,
        RANK() OVER (
            ORDER BY lifetime_revenue DESC
        ) AS customer_revenue_rank

    FROM customer_clv
),

revenue_percentiles AS (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (
            ORDER BY lifetime_revenue
        ) AS p25_revenue,

        PERCENTILE_CONT(0.50) WITHIN GROUP (
            ORDER BY lifetime_revenue
        ) AS median_revenue,

        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY lifetime_revenue
        ) AS p75_revenue

    FROM customer_clv
)

SELECT
    cm.customer_unique_id,
    cm.first_purchase_date,
    cm.last_purchase_date,
    cm.customer_lifetime_days,
    cm.lifetime_orders,
    cm.lifetime_revenue,
    ROUND(cm.average_order_value, 2) AS average_order_value,
    ROUND(cm.revenue_contribution_pct, 4)
        AS revenue_contribution_pct,
    cm.customer_revenue_rank,

    CASE
        WHEN cm.lifetime_revenue >= (
            SELECT p75_revenue
            FROM revenue_percentiles
        )
        THEN 'Premium Value'

        WHEN cm.lifetime_revenue >= (
            SELECT median_revenue
            FROM revenue_percentiles
        )
        THEN 'High Value'

        WHEN cm.lifetime_revenue >= (
            SELECT p25_revenue
            FROM revenue_percentiles
        )
        THEN 'Medium Value'

        ELSE 'Low Value'
    END AS customer_segment

FROM customer_metrics AS cm

ORDER BY
    cm.customer_revenue_rank,
    cm.customer_unique_id;
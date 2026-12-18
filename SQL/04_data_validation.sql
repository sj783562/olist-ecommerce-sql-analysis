-- ============================================================
-- Project: E-Commerce Sales & Business Performance Analysis
-- Database: olist_ecommerce
-- Purpose: Data quality assessment and validation
-- Dataset: Olist Brazilian E-Commerce Public Dataset
-- ============================================================


-- ============================================================
-- 1. ROW COUNT VALIDATION
-- Purpose: Verify the number of records in each table.
-- ============================================================

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
ORDER BY table_name;


-- ============================================================
-- 2. PRIMARY KEY VALIDATION
-- Purpose: Check whether primary key columns contain NULLs
--          or duplicate values.
-- Note: Composite primary keys are checked separately.
-- ============================================================

-- Customers
SELECT
    COUNT(*) AS total_rows,
    COUNT(customer_id) AS non_null_customer_ids,
    COUNT(DISTINCT customer_id) AS unique_customer_ids
FROM customers;

-- Sellers
SELECT
    COUNT(*) AS total_rows,
    COUNT(seller_id) AS non_null_seller_ids,
    COUNT(DISTINCT seller_id) AS unique_seller_ids
FROM sellers;

-- Products
SELECT
    COUNT(*) AS total_rows,
    COUNT(product_id) AS non_null_product_ids,
    COUNT(DISTINCT product_id) AS unique_product_ids
FROM products;

-- Orders
SELECT
    COUNT(*) AS total_rows,
    COUNT(order_id) AS non_null_order_ids,
    COUNT(DISTINCT order_id) AS unique_order_ids
FROM orders;

-- Category translation
SELECT
    COUNT(*) AS total_rows,
    COUNT(product_category_name) AS non_null_categories,
    COUNT(DISTINCT product_category_name) AS unique_categories
FROM category_translation;

-- Geolocation
SELECT
    COUNT(*) AS total_rows,
    COUNT(geolocation_id) AS non_null_geolocation_ids,
    COUNT(DISTINCT geolocation_id) AS unique_geolocation_ids
FROM geolocation;


-- Composite primary key validation

-- Order items
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (order_id, order_item_id)) AS unique_key_combinations
FROM order_items;

-- Order payments
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (order_id, payment_sequential)) AS unique_key_combinations
FROM order_payments;

-- Order reviews
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (review_id, order_id)) AS unique_key_combinations
FROM order_reviews;

-- ============================================================
-- 3. FOREIGN KEY INTEGRITY
-- Purpose: Identify records that do not match their parent
--          records in related tables.
-- ============================================================

-- Orders -> Customers
SELECT
    COUNT(*) AS total_orders,
    COUNT(c.customer_id) AS matched_customers,
    COUNT(*) - COUNT(c.customer_id) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id;

-- Order items -> Orders
SELECT
    COUNT(*) AS total_order_items,
    COUNT(o.order_id) AS matched_orders,
    COUNT(*) - COUNT(o.order_id) AS unmatched_orders
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id;

-- Order items -> Products
SELECT
    COUNT(*) AS total_order_items,
    COUNT(p.product_id) AS matched_products,
    COUNT(*) - COUNT(p.product_id) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id;

-- Order items -> Sellers
SELECT
    COUNT(*) AS total_order_items,
    COUNT(s.seller_id) AS matched_sellers,
    COUNT(*) - COUNT(s.seller_id) AS unmatched_sellers
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id;

-- Order payments -> Orders
SELECT
    COUNT(*) AS total_payments,
    COUNT(o.order_id) AS matched_orders,
    COUNT(*) - COUNT(o.order_id) AS unmatched_orders
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id;

-- Order reviews -> Orders
SELECT
    COUNT(*) AS total_reviews,
    COUNT(o.order_id) AS matched_orders,
    COUNT(*) - COUNT(o.order_id) AS unmatched_orders
FROM order_reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id;

-- Products -> Category translation
-- Some products have NULL categories or categories without
-- an English translation. These are documented, not deleted.

SELECT
    COUNT(*) AS total_products,
    COUNT(p.product_category_name) AS products_with_category,
    COUNT(ct.product_category_name) AS matched_categories,
    COUNT(p.product_category_name)
        - COUNT(ct.product_category_name) AS unmatched_categories
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name;

-- ============================================================
-- 4. MISSING VALUE ANALYSIS
-- Purpose: Identify missing values in important columns.
-- ============================================================

-- Orders
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
    ) AS missing_purchase_timestamp,
    COUNT(*) FILTER (
        WHERE order_approved_at IS NULL
    ) AS missing_approval_timestamp,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery_timestamp,
    COUNT(*) FILTER (
        WHERE order_estimated_delivery_date IS NULL
    ) AS missing_estimated_delivery
FROM orders;

-- Order status and missing timestamps
SELECT
    order_status,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_approved_at IS NULL
    ) AS missing_approval,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Order items
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product_id,
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS missing_seller_id,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS missing_freight
FROM order_items;

-- Order payments
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE payment_sequential IS NULL) AS missing_payment_sequence,
    COUNT(*) FILTER (WHERE payment_type IS NULL) AS missing_payment_type,
    COUNT(*) FILTER (WHERE payment_installments IS NULL) AS missing_installments,
    COUNT(*) FILTER (WHERE payment_value IS NULL) AS missing_payment_value
FROM order_payments;

-- Order reviews
SELECT
    COUNT(*) AS total_reviews,
    COUNT(*) FILTER (WHERE review_id IS NULL) AS missing_review_id,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE review_score IS NULL) AS missing_review_score,
    COUNT(*) FILTER (WHERE review_comment_title IS NULL) AS missing_comment_title,
    COUNT(*) FILTER (WHERE review_comment_message IS NULL) AS missing_comment_message,
    COUNT(*) FILTER (WHERE review_creation_date IS NULL) AS missing_creation_date,
    COUNT(*) FILTER (WHERE review_answer_timestamp IS NULL) AS missing_answer_timestamp
FROM order_reviews;

-- Customers
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL) AS missing_unique_id,
    COUNT(*) FILTER (WHERE customer_zip_code_prefix IS NULL) AS missing_zip,
    COUNT(*) FILTER (WHERE customer_city IS NULL) AS missing_city,
    COUNT(*) FILTER (WHERE customer_state IS NULL) AS missing_state
FROM customers;

-- Products
SELECT
    COUNT(*) AS total_products,
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS missing_category,
    COUNT(*) FILTER (WHERE product_weight_g IS NULL) AS missing_weight,
    COUNT(*) FILTER (WHERE product_length_cm IS NULL) AS missing_length,
    COUNT(*) FILTER (WHERE product_height_cm IS NULL) AS missing_height,
    COUNT(*) FILTER (WHERE product_width_cm IS NULL) AS missing_width
FROM products;

-- Sellers
SELECT
    COUNT(*) AS total_sellers,
    COUNT(*) FILTER (WHERE seller_zip_code_prefix IS NULL) AS missing_zip,
    COUNT(*) FILTER (WHERE seller_city IS NULL) AS missing_city,
    COUNT(*) FILTER (WHERE seller_state IS NULL) AS missing_state
FROM sellers;

-- Geolocation
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE geolocation_zip_code_prefix IS NULL) AS missing_zip,
    COUNT(*) FILTER (WHERE geolocation_lat IS NULL) AS missing_latitude,
    COUNT(*) FILTER (WHERE geolocation_lng IS NULL) AS missing_longitude
FROM geolocation;

-- ============================================================
-- 5. DUPLICATE VALIDATION
-- Purpose: Identify duplicate primary keys and repeated records.
-- ============================================================

-- Duplicate customer IDs
SELECT customer_id, COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Repeated customer unique IDs
-- Expected: one real customer can have multiple customer IDs.
SELECT
    customer_unique_id,
    COUNT(*) AS occurrences
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- Duplicate seller IDs
SELECT seller_id, COUNT(*) AS occurrences
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- Duplicate product IDs
SELECT product_id, COUNT(*) AS occurrences
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Duplicate order IDs
SELECT order_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Duplicate order item composite keys
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS occurrences
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- Duplicate payment composite keys
SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS occurrences
FROM order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

-- Duplicate review composite keys
SELECT
    review_id,
    order_id,
    COUNT(*) AS occurrences
FROM order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

-- Repeated review IDs across different orders
-- Expected in this dataset; composite key is (review_id, order_id).
SELECT
    review_id,
    COUNT(*) AS occurrences
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- Duplicate category names
SELECT
    product_category_name,
    COUNT(*) AS occurrences
FROM category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;

-- Exact duplicate geolocation records
-- Repeated ZIP prefixes alone are expected.
SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    COUNT(*) AS occurrences
FROM geolocation
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- ============================================================
-- 6. NUMERIC VALUE CONSISTENCY
-- Purpose: Identify negative, zero or out-of-range values.
-- ============================================================

-- Review score range
SELECT
    COUNT(*) AS total_reviews,
    COUNT(*) FILTER (
        WHERE review_score < 1 OR review_score > 5
    ) AS invalid_review_scores,
    MIN(review_score) AS minimum_score,
    MAX(review_score) AS maximum_score
FROM order_reviews;

-- Order item price
SELECT
    COUNT(*) AS total_items,
    COUNT(*) FILTER (WHERE price < 0) AS negative_prices,
    COUNT(*) FILTER (WHERE price = 0) AS zero_prices,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    ROUND(AVG(price), 2) AS average_price
FROM order_items;

-- Freight value
SELECT
    COUNT(*) AS total_items,
    COUNT(*) FILTER (WHERE freight_value < 0) AS negative_freight,
    COUNT(*) FILTER (WHERE freight_value = 0) AS zero_freight,
    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight,
    ROUND(AVG(freight_value), 2) AS average_freight
FROM order_items;

-- Payment value
SELECT
    COUNT(*) AS total_payments,
    COUNT(*) FILTER (WHERE payment_value < 0) AS negative_payments,
    COUNT(*) FILTER (WHERE payment_value = 0) AS zero_payments,
    MIN(payment_value) AS minimum_payment,
    MAX(payment_value) AS maximum_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM order_payments;

-- Product measurements
SELECT
    COUNT(*) AS total_products,
    COUNT(*) FILTER (WHERE product_weight_g < 0) AS negative_weights,
    COUNT(*) FILTER (WHERE product_weight_g = 0) AS zero_weights,
    COUNT(*) FILTER (WHERE product_length_cm <= 0) AS invalid_lengths,
    COUNT(*) FILTER (WHERE product_height_cm <= 0) AS invalid_heights,
    COUNT(*) FILTER (WHERE product_width_cm <= 0) AS invalid_widths
FROM products;

-- Payment installments
SELECT
    payment_type,
    COUNT(*) AS total_records,
    MIN(payment_installments) AS minimum_installments,
    MAX(payment_installments) AS maximum_installments,
    COUNT(*) FILTER (
        WHERE payment_installments <= 0
    ) AS invalid_installments
FROM order_payments
GROUP BY payment_type
ORDER BY total_records DESC;

-- ============================================================
-- 7. TIMESTAMP CONSISTENCY
-- Purpose: Identify records with unexpected event sequences.
-- ============================================================

-- Order timestamp sequence validation
SELECT
    COUNT(*) FILTER (
        WHERE order_approved_at < order_purchase_timestamp
    ) AS approval_before_purchase,

    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date < order_approved_at
    ) AS carrier_before_approval,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date < order_delivered_carrier_date
    ) AS delivery_before_carrier,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date < order_purchase_timestamp
    ) AS delivery_before_purchase
FROM orders;

-- Review timestamp consistency
SELECT
    COUNT(*) AS total_reviews,

    COUNT(*) FILTER (
        WHERE review_answer_timestamp < review_creation_date
    ) AS answer_before_creation,

    COUNT(*) FILTER (
        WHERE review_answer_timestamp = review_creation_date
    ) AS same_timestamp,

    COUNT(*) FILTER (
        WHERE review_answer_timestamp > review_creation_date
    ) AS answer_after_creation
FROM order_reviews;

-- ============================================================
-- 8. DELIVERY PERFORMANCE VALIDATION
-- Purpose: Compare actual delivery dates against estimates.
-- Scope: Orders marked as delivered.
-- ============================================================

SELECT
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS delivered_late,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date <= order_estimated_delivery_date
    ) AS delivered_on_time_or_early,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery_date
FROM orders
WHERE order_status = 'delivered';

-- ============================================================
-- 9. GEOGRAPHIC DATA VALIDATION
-- Purpose: Check latitude and longitude ranges.
-- ============================================================

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE geolocation_lat < -90
           OR geolocation_lat > 90
    ) AS invalid_latitudes,

    COUNT(*) FILTER (
        WHERE geolocation_lng < -180
           OR geolocation_lng > 180
    ) AS invalid_longitudes,

    MIN(geolocation_lat) AS minimum_latitude,
    MAX(geolocation_lat) AS maximum_latitude,
    MIN(geolocation_lng) AS minimum_longitude,
    MAX(geolocation_lng) AS maximum_longitude
FROM geolocation;

-- ============================================================
-- 10. CATEGORICAL VALUE VALIDATION
-- Purpose: Identify available order statuses and payment types.
-- ============================================================

-- Order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Payment method distribution
SELECT
    payment_type,
    COUNT(*) AS total_records
FROM order_payments
GROUP BY payment_type
ORDER BY total_records DESC;


-- End of data validation
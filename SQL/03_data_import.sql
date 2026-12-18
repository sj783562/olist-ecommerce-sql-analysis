-- =====================================================
-- Project: E-Commerce Sales & Business Performance Analysis
-- Database: olist_ecommerce
-- Purpose: Import CSV data into PostgreSQL tables
-- Dataset: Olist Brazilian E-Commerce Public Dataset
-- =====================================================

-- IMPORTANT:
-- Run this script from the project root directory.
-- Relative paths below assume the Data folder is in the project root.

-- Import customers
\copy customers FROM 'Data/olist_customers_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import sellers
\copy sellers FROM 'Data/olist_sellers_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import products
\copy products FROM 'Data/olist_products_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import category translations
\copy category_translation FROM 'Data/product_category_name_translation.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import orders
\copy orders FROM 'Data/olist_orders_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import order items
\copy order_items FROM 'Data/olist_order_items_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import order payments
\copy order_payments FROM 'Data/olist_order_payments_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Import geolocation
\copy geolocation (geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state) FROM 'Data/olist_geolocation_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Order reviews were imported through a staging table
-- because review_id repeats across different orders.

CREATE TEMP TABLE order_reviews_staging (
    review_id VARCHAR(32),
    order_id VARCHAR(32),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

\copy order_reviews_staging FROM 'Data/olist_order_reviews_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

INSERT INTO order_reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM order_reviews_staging;

-- End of data import
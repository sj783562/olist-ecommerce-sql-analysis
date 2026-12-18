# Data Dictionary — Olist E-Commerce Dataset

## 1. Overview

The Olist database contains nine relational tables covering customers, sellers, products, orders, payments, reviews, category translations, and geolocation.

The database was created using PostgreSQL. Each table has a defined structure, appropriate data types, and primary keys. Foreign keys connect the main transactional tables.

This document describes the database structure, column definitions, table grain, and relationships.

## 2. Database Tables

| Table | Description | Primary Key |
|---|---|---|
| customers | Customer identification and location information | customer_id |
| sellers | Seller identification and location information | seller_id |
| products | Product details and physical attributes | product_id |
| category_translation | Original product categories and English translations | product_category_name |
| orders | Order information, status, and timestamps | order_id |
| order_items | Individual products included in orders | order_id, order_item_id |
| order_payments | Payment transactions associated with orders | order_id, payment_sequential |
| order_reviews | Customer review scores and written feedback | review_id, order_id |
| geolocation | Geographic coordinates and ZIP code information | geolocation_id |

## 3. Detailed Table Definitions

### 3.1 customers

**Purpose:** Stores customer identification and location information.

**Table grain:** One row per customer record.

| Column | Data Type | Key | Description |
|---|---|---|---|
| customer_id | VARCHAR(32) | PK | Unique customer record identifier |
| customer_unique_id | VARCHAR(32) | — | Identifier used to recognize the same customer across orders |
| customer_zip_code_prefix | VARCHAR(5) | — | Customer ZIP code prefix |
| customer_city | VARCHAR(100) | — | Customer city |
| customer_state | CHAR(2) | — | Customer state abbreviation |

### 3.2 sellers

**Purpose:** Stores seller identification and location information.

**Table grain:** One row per seller.

| Column | Data Type | Key | Description |
|---|---|---|---|
| seller_id | VARCHAR(32) | PK | Unique seller identifier |
| seller_zip_code_prefix | VARCHAR(5) | — | Seller ZIP code prefix |
| seller_city | VARCHAR(100) | — | Seller city |
| seller_state | CHAR(2) | — | Seller state abbreviation |

### 3.3 products

**Purpose:** Stores product information and physical characteristics.

**Table grain:** One row per product.

| Column | Data Type | Key | Description |
|---|---|---|---|
| product_id | VARCHAR(32) | PK | Unique product identifier |
| product_category_name | VARCHAR(100) | Logical relationship | Original product category |
| product_name_length | INTEGER | — | Product name length |
| product_description_length | INTEGER | — | Product description length |
| product_photos_qty | INTEGER | — | Number of product photos |
| product_weight_g | INTEGER | — | Product weight in grams |
| product_length_cm | INTEGER | — | Product length in centimeters |
| product_height_cm | INTEGER | — | Product height in centimeters |
| product_width_cm | INTEGER | — | Product width in centimeters |

**Note:** `product_category_name` corresponds to `category_translation.product_category_name`, but no foreign key constraint is defined in the current database schema.

### 3.4 category_translation

**Purpose:** Maps original product category names to English category names.

**Table grain:** One row per original product category.

| Column | Data Type | Key | Description |
|---|---|---|---|
| product_category_name | VARCHAR(100) | PK | Original product category name |
| product_category_name_english | VARCHAR(100) | — | English translation of the category |

### 3.5 orders

**Purpose:** Stores order-level information, customer references, order status, and important timestamps.

**Table grain:** One row per order.

| Column | Data Type | Key | Description |
|---|---|---|---|
| order_id | VARCHAR(32) | PK | Unique order identifier |
| customer_id | VARCHAR(32) | FK | Customer who placed the order |
| order_status | VARCHAR(20) | — | Recorded order status |
| order_purchase_timestamp | TIMESTAMP | — | Date and time the order was placed |
| order_approved_at | TIMESTAMP | — | Order approval timestamp |
| order_delivered_carrier_date | TIMESTAMP | — | Date the order was handed to the carrier |
| order_delivered_customer_date | TIMESTAMP | — | Date the order was delivered to the customer |
| order_estimated_delivery_date | TIMESTAMP | — | Estimated delivery date |

**Foreign key:** `customer_id` references `customers.customer_id`.

### 3.6 order_items

**Purpose:** Stores product-level details for each order, including seller information, selling price, and freight charges.

**Table grain:** One row per product item within an order.

| Column | Data Type | Key | Description |
|---|---|---|---|
| order_id | VARCHAR(32) | PK, FK | Associated order identifier |
| order_item_id | INTEGER | PK | Sequential item number within an order |
| product_id | VARCHAR(32) | FK | Product included in the order |
| seller_id | VARCHAR(32) | FK | Seller associated with the item |
| shipping_limit_date | TIMESTAMP | — | Seller shipping deadline |
| price | NUMERIC(10,2) | — | Product selling price |
| freight_value | NUMERIC(10,2) | — | Freight charge associated with the item |

**Composite primary key:** (`order_id`, `order_item_id`).

**Foreign keys:**
- `order_id` references `orders.order_id`.
- `product_id` references `products.product_id`.
- `seller_id` references `sellers.seller_id`.

### 3.7 order_payments

**Purpose:** Stores payment transaction details associated with orders.

**Table grain:** One payment record within an order.

| Column | Data Type | Key | Description |
|---|---|---|---|
| order_id | VARCHAR(32) | PK, FK | Associated order identifier |
| payment_sequential | INTEGER | PK | Sequential payment number within an order |
| payment_type | VARCHAR(30) | — | Payment method |
| payment_installments | INTEGER | — | Number of payment installments |
| payment_value | NUMERIC(10,2) | — | Payment amount |

**Composite primary key:** (`order_id`, `payment_sequential`).

**Foreign key:** `order_id` references `orders.order_id`.

### 3.8 order_reviews

**Purpose:** Stores customer review scores and optional written feedback.

**Table grain:** One review record associated with an order.

| Column | Data Type | Key | Description |
|---|---|---|---|
| review_id | VARCHAR(32) | PK | Review identifier |
| order_id | VARCHAR(32) | PK, FK | Associated order identifier |
| review_score | INTEGER | — | Customer review rating |
| review_comment_title | TEXT | — | Optional review title |
| review_comment_message | TEXT | — | Optional written review |
| review_creation_date | TIMESTAMP | — | Review creation timestamp |
| review_answer_timestamp | TIMESTAMP | — | Review response timestamp |

**Composite primary key:** (`review_id`, `order_id`).

**Foreign key:** `order_id` references `orders.order_id`.

**Note:** Review IDs can repeat across different orders. Therefore, both columns are required to uniquely identify a review record.

### 3.9 geolocation

**Purpose:** Stores geographic coordinates and location information associated with ZIP code prefixes.

**Table grain:** One geolocation record.

| Column | Data Type | Key | Description |
|---|---|---|---|
| geolocation_id | BIGINT | PK | Generated unique row identifier |
| geolocation_zip_code_prefix | VARCHAR(5) | — | ZIP code prefix |
| geolocation_lat | NUMERIC(10,7) | — | Geographic latitude |
| geolocation_lng | NUMERIC(10,7) | — | Geographic longitude |
| geolocation_city | VARCHAR(100) | — | City associated with the record |
| geolocation_state | CHAR(2) | — | State abbreviation |

**Note:** `geolocation_id` uses PostgreSQL's identity column feature. ZIP code prefixes are not unique, so they cannot serve as the primary key.

## 4. Primary Key and Foreign Key Summary

### Primary Keys

| Table | Primary Key |
|---|---|
| customers | customer_id |
| sellers | seller_id |
| products | product_id |
| category_translation | product_category_name |
| orders | order_id |
| order_items | order_id, order_item_id |
| order_payments | order_id, payment_sequential |
| order_reviews | review_id, order_id |
| geolocation | geolocation_id |

### Foreign Keys

| Child Table | Foreign Key | Referenced Table | Referenced Column |
|---|---|---|---|
| orders | customer_id | customers | customer_id |
| order_items | order_id | orders | order_id |
| order_items | product_id | products | product_id |
| order_items | seller_id | sellers | seller_id |
| order_payments | order_id | orders | order_id |
| order_reviews | order_id | orders | order_id |

### Logical Relationship

| Table | Related Table | Relationship Column |
|---|---|---|
| products | category_translation | product_category_name |

The category relationship is used during analysis but is not enforced through a foreign key constraint.

## 5. Relationship Overview

- One customer can place multiple orders.
- One order can contain multiple order items.
- One product can appear in multiple order items.
- One seller can be associated with multiple order items.
- One order can have multiple payment records.
- One order can have multiple review records.
- Multiple products can belong to the same translated category.
- Geolocation records are maintained separately and ZIP code prefixes can repeat.

## 6. Important Analytical Considerations

1. `customer_id` identifies a customer record, while `customer_unique_id` is used to recognize customers across orders.
2. Orders can contain multiple order items. Order-level metrics should account for this difference in table grain.
3. Orders can have multiple payment records. Payment-level and order-level metrics should be distinguished.
4. Review IDs can repeat across different orders. The composite key identifies individual review records.
5. Product revenue is calculated using `order_items.price`.
6. Freight charges are stored separately from product prices.
7. ZIP code prefixes are stored as VARCHAR to preserve leading zeros.
8. Missing values are retained where appropriate and considered during analysis.
9. The geolocation table contains repeated ZIP code prefixes and geographic records.

## 7. Database Design Summary

The database follows a relational structure designed to support e-commerce business analysis.

Primary keys provide unique record identification, while foreign keys maintain referential integrity across the main transactional tables.

The distinction between order-level, item-level, payment-level, and review-level records is important for accurate aggregation and business reporting.
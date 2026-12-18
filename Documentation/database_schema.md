# Database Schema — Olist E-Commerce Project

## 1. Overview

The project uses a relational database built in PostgreSQL.

The database contains nine tables connected through primary keys and foreign keys. The schema represents relationships between customers, orders, products, sellers, payments, reviews, and supporting reference data.

The database was designed to support structured business analysis while maintaining data integrity across the main transactional tables.

## 2. Database Tables

The database contains the following nine tables:

| Table | Description |
|---|---|
| customers | Customer identification and location information |
| sellers | Seller identification and location information |
| products | Product details and physical attributes |
| category_translation | Original product categories and English translations |
| orders | Order information, status, and timestamps |
| order_items | Individual products included in orders |
| order_payments | Payment transactions associated with orders |
| order_reviews | Customer review scores and written feedback |
| geolocation | Geographic coordinates and ZIP code information |

## 3. Database Architecture

The database follows a relational structure with three main groups of tables.

### 3.1 Customer and Seller Tables

- `customers`
- `sellers`

These tables store customer and seller identification and location information.

### 3.2 Transactional Tables

- `orders`
- `order_items`
- `order_payments`
- `order_reviews`

These tables store order activity, purchased products, payment transactions, and customer feedback.

### 3.3 Product and Reference Tables

- `products`
- `category_translation`
- `geolocation`

These tables provide product information, category translations, and geographic reference data.

The database uses primary keys to identify records and foreign keys to connect the main transactional tables.

## 4. Primary Key Structure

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

Composite primary keys are used in `order_items`, `order_payments`, and `order_reviews` because a single column does not uniquely identify records in these tables.

## 5. Foreign Key Relationships

The following foreign key constraints are defined in the PostgreSQL database.

| Child Table | Foreign Key | Referenced Table | Referenced Column |
|---|---|---|---|
| orders | customer_id | customers | customer_id |
| order_items | order_id | orders | order_id |
| order_items | product_id | products | product_id |
| order_items | seller_id | sellers | seller_id |
| order_payments | order_id | orders | order_id |
| order_reviews | order_id | orders | order_id |

### Logical Relationship — Product Categories

The `products.product_category_name` column corresponds to `category_translation.product_category_name`.

This relationship is used to translate original product category names into English during analysis.

However, a foreign key constraint between these two tables has not been defined in the PostgreSQL schema.

## 6. Relationship Explanation

- One customer can place multiple orders.
- One order can contain multiple order items.
- One product can appear in multiple order items.
- One seller can be associated with multiple order items.
- One order can have multiple payment records.
- One order can have multiple review records.
- Multiple products can belong to the same translated category.

The geolocation table is maintained separately as a reference table. ZIP code prefixes can repeat and are therefore not used as unique identifiers.

## 7. Design Considerations

- Primary keys ensure unique identification of records.
- Composite primary keys are used where a single column does not uniquely identify a record.
- Foreign keys maintain referential integrity between the main transactional tables.
- ZIP code prefixes are stored as VARCHAR to preserve leading zeros.
- The geolocation table uses a generated identity column because ZIP code prefixes are not unique.
- Missing optional values are retained rather than automatically removed.
- Product category translation is performed through a logical relationship rather than an enforced foreign key.

## 8. Analytical Grain

Understanding table grain is important to avoid incorrect aggregations and duplicated metrics.

| Table | Grain |
|---|---|
| customers | One customer record |
| sellers | One seller record |
| products | One product record |
| category_translation | One original product category |
| orders | One order |
| order_items | One product item within an order |
| order_payments | One payment record within an order |
| order_reviews | One review record associated with an order |
| geolocation | One geolocation record |

### Important Analytical Considerations

- The `orders` table is used for order-level analysis.
- The `order_items` table is used for product-level revenue and sales analysis.
- The `order_payments` table is used for payment-level analysis.
- The `order_reviews` table is used for review-level analysis.
- Joining tables with different grains requires care to avoid duplicated revenue, order counts, or review metrics.

## 9. Database Design Summary

The database follows a relational structure designed to support e-commerce business analysis.

Primary keys provide unique record identification, while foreign keys maintain referential integrity across the main transactional tables.

The distinction between order-level, item-level, payment-level, and review-level records is important for accurate aggregation and business reporting.

The resulting database supports sales analysis, customer behaviour analysis, seller performance, payment analysis, delivery performance, and customer satisfaction analysis using PostgreSQL.
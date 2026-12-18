# Project Methodology

## 1. Data Source

This project uses the Olist Brazilian E-Commerce Public Dataset, which contains historical marketplace data covering customers, sellers, products, orders, payments, reviews, and geolocation.

## 2. Database Setup

- Created a PostgreSQL database named `olist_ecommerce`.
- Designed relational tables for the nine dataset files.
- Defined primary keys, composite primary keys, and foreign key relationships.
- Used appropriate data types for identifiers, timestamps, numerical values, and text fields.

## 3. Data Import

- Imported the CSV files into PostgreSQL using the `\copy` command.
- Imported order reviews through a temporary staging table because review IDs can repeat across different orders.
- Preserved ZIP code prefixes as text to retain leading zeros.

## 4. Data Quality Assessment

Performed validation checks to examine:

- Record counts
- Primary key uniqueness
- Foreign key integrity
- Missing values
- Duplicate records
- Numeric value consistency
- Timestamp consistency
- Delivery date consistency
- Geographic data validity
- Categorical value distributions

Data quality issues were documented rather than automatically removing records without justification.

## 5. Business Analysis

Used SQL queries to analyze:

- Overall business performance
- Monthly revenue trends
- Product category performance
- Customer purchasing behaviour
- Seller performance
- Payment methods and installments
- Delivery and logistics performance
- Customer satisfaction
- Revenue concentration and Pareto analysis

## 6. Advanced Analysis

Applied advanced SQL techniques to explore:

- Order basket segmentation
- Product sales performance and pricing
- RFM customer segmentation
- Monthly customer cohort retention
- Historical customer value segmentation

Techniques included Common Table Expressions (CTEs), subqueries, joins, aggregate functions, window functions, percentile calculations, ranking functions, and date functions.

## 7. Final KPI Summary

Created a consolidated SQL file containing six key performance indicators:

1. Overall Sales Performance
2. Customer Performance
3. Delivery Performance
4. Payment Performance
5. Seller Performance
6. Customer Satisfaction

## 8. SQL Techniques Used

The project demonstrates a range of PostgreSQL SQL concepts commonly used in data analyst workflows.

### Data Retrieval and Transformation
- SELECT, WHERE, ORDER BY, LIMIT
- Filtering and pattern matching
- CASE expressions
- UNION
- String and date functions

### Data Aggregation
- GROUP BY and HAVING
- Aggregate functions
- Statistical aggregation
- ROLLUP, CUBE, and GROUPING SETS
- Conditional aggregation and data pivoting

### Data Analysis
- Joins and subqueries
- Common Table Expressions (CTEs)
- Window functions and window frames
- Ranking and distribution functions
- LAG and other analytical functions
- Percentile calculations

### Advanced Business Analysis
- Revenue concentration and Pareto analysis
- Customer segmentation using RFM
- Monthly cohort activity analysis
- Historical customer value segmentation
- Order basket-size analysis
- Time-series analysis

## 9. Analytical Assumptions

- Canceled and unavailable orders are excluded from most sales and performance analyses.
- Revenue generally represents the sum of order item prices and excludes freight charges unless explicitly stated otherwise.
- Customer-level analysis uses `customer_unique_id` to identify unique customers.
- Delivery performance is evaluated using actual delivery dates against estimated delivery dates.
- Customer reviews are order-level observations.
- Customer lifetime value analysis represents historical spending, not a prediction of future revenue.
- Cohort retention includes months with recorded customer activity; months without activity are not generated.
- Installment segmentation uses the maximum installment count recorded for an order when multiple payment records exist.
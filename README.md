# E-Commerce Sales & Business Performance Analysis

## Project Overview

This project analyzes the **Olist Brazilian E-Commerce Public Dataset** using PostgreSQL to explore sales performance, customer purchasing behaviour, product categories, seller performance, payment methods, delivery operations, and customer satisfaction.

The objective is to transform raw e-commerce data into meaningful business insights using SQL and answer practical business questions that support data-driven decision-making.

## Business Objectives

- Analyze overall sales performance and monthly revenue trends.
- Understand customer purchasing behaviour and repeat purchases.
- Identify high-performing product categories.
- Evaluate seller performance and revenue contribution.
- Analyze payment methods and transaction patterns.
- Measure delivery performance and identify late deliveries.
- Explore customer satisfaction through review analysis.
- Segment customers using RFM and historical customer value analysis.
- Analyze customer cohorts and order basket sizes.

## Dataset

**Dataset:** Brazilian E-Commerce Public Dataset by Olist

**Source:** Kaggle

**Original Provider:** Olist

**License:** Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)

The dataset contains anonymized commercial e-commerce data covering orders made between 2016 and 2018.

It includes information about customers, orders, products, sellers, payments, reviews, and geolocation.

**Note:** The original dataset files are not included in this repository. Download them from the original Kaggle source and place all nine CSV files inside the `Data/` folder before running the SQL scripts.

The dataset is subject to its original license. The license in this repository applies only to the original project code and documentation, not to the third-party dataset.

### Dataset Size

| Table | Records |
|---|---:|
| Customers | 99,441 |
| Orders | 99,441 |
| Order Items | 112,650 |
| Order Payments | 103,886 |
| Order Reviews | 99,224 |
| Products | 32,951 |
| Sellers | 3,095 |
| Category Translation | 71 |
| Geolocation | 1,000,163 |
| **Total** | **1,550,922** |

## Tools & Technologies

- **PostgreSQL 18** – Database management and SQL analysis.
- **SQL** – Data exploration, cleaning, aggregation, segmentation, and business analysis.
- **Visual Studio Code** – SQL development environment.
- **Git & GitHub** – Version control and project documentation.

## SQL Skills Demonstrated

- Data exploration and data quality validation
- Filtering, sorting, and conditional logic
- Joins and subqueries
- Common Table Expressions (CTEs)
- Aggregate and statistical functions
- Window functions and window frames
- Ranking and customer segmentation
- ROLLUP, CUBE, and GROUPING SETS
- Date and string functions
- Time-series analysis
- Pivoting and conditional aggregation
- RFM analysis
- Cohort analysis
- Pareto analysis

## Project Structure

```text
Olist-Ecommerce-SQL-Analysis/
│
├── Data/
│   └── README.md
│
├── SQL/
│   ├── 01_database_setup.sql
│   ├── 02_table_creation.sql
│   ├── 03_data_import.sql
│   ├── 04_data_validation.sql
│   ├── 05_business_analysis.sql
│   ├── 06_advanced_analysis.sql
│   └── 07_final_insights.sql
│
├── Documentation/
│   ├── business_problem.md
│   ├── data_dictionary.md
│   ├── database_schema.md
│   ├── methodology.md
│   └── data_quality_findings.md
│
├── Results/
│   ├── business_findings.md
│   └── recommendations.md
│
├── Images/
│
├── .gitignore
├── LICENSE
└── README.md
```

## Database Schema

The following Entity Relationship Diagram (ERD) illustrates the PostgreSQL database structure, including its nine tables and primary/foreign key relationships.

![Olist Database ERD](Images/database_erd.png)

## Project Screenshots

### Database Entity Relationship Diagram

![Database ERD](Images/database_erd.png)

### Data Validation

![Data Validation](Images/data_validation.png)

### Monthly Sales Analysis

![Monthly Revenue Trend](Images/sales_analysis.png)

### Customer Segmentation

![RFM Customer Analysis](Images/customer_analysis.png)

### Delivery Performance

![Delivery Analysis](Images/delivery_analysis.png)

### Final Business KPIs

![Final KPIs](Images/final_kpis.png)

## Analysis Sections

### Business Analysis

- Overall business performance
- Monthly revenue trends
- Product category performance
- Customer purchasing behaviour
- Seller performance
- Payment analysis
- Delivery and logistics analysis
- Customer review analysis
- Pareto analysis

### Advanced Analysis

- Order basket-size analysis
- Product sales performance and segmentation
- RFM customer segmentation
- Monthly cohort retention analysis
- Historical customer value segmentation

### Final Business Insights

The project also includes a final SQL file containing consolidated business KPIs covering:

- Sales performance
- Customer performance
- Delivery performance
- Payment performance
- Seller performance
- Customer satisfaction

## Key Findings

- Total eligible product revenue was **R$13.49 million**.
- The analysis identified **94,983 eligible customers**.
- Repeat customers represented **3.04%** of eligible customers.
- Credit cards contributed approximately **78.47%** of eligible payment value.
- Approximately **91.89%** of delivered orders with recorded delivery dates arrived on time or early.
- Health & Beauty generated the highest product category revenue.
- Late deliveries were associated with substantially lower customer review scores.
- Historical customer value analysis identified four spending segments: Low, Medium, High, and Premium.

## How to Run This Project

### Prerequisites

Install the following tools:

- PostgreSQL
- Visual Studio Code
- Git

### 1. Download the Dataset

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Download the Olist Brazilian E-Commerce Public Dataset from Kaggle and place all nine CSV files inside the project's `Data/` folder.

### 2. Open the Project Folder

Open a terminal in the project root directory (`Olist_analytics_project`).

### 3. Create the Database

Connect to PostgreSQL:

```bash
psql -h localhost -p 5432 -U postgres -d postgres
```

Execute:

```sql
\i SQL/01_database_setup.sql
```

### 4. Connect to the Project Database

```sql
\c olist_ecommerce
```

### 5. Create Database Tables

```sql
\i SQL/02_table_creation.sql
```

### 6. Import CSV Data

```sql
\i SQL/03_data_import.sql
```

**Important:** The import script uses relative paths. Run PostgreSQL's `psql` from the project root directory so it can locate the CSV files inside `Data/`.

### 7. Validate the Data

```sql
\i SQL/04_data_validation.sql
```

Review the validation outputs before proceeding.

### 8. Run Business Analysis

Execute the following scripts in order:

| SQL File | Purpose |
|---|---|
| `05_business_analysis.sql` | Business performance, sales trends, customer behaviour, seller performance, payments, delivery, reviews, and Pareto analysis |
| `06_advanced_analysis.sql` | Basket analysis, product segmentation, RFM, cohort analysis, and historical customer value analysis |
| `07_final_insights.sql` | Consolidated business performance KPIs |

Run each script:

```sql
\i SQL/05_business_analysis.sql
\i SQL/06_advanced_analysis.sql
\i SQL/07_final_insights.sql
```

All analysis scripts can be rerun after the database has been populated and validated.

## Data Quality & Methodology

Data quality checks were performed before business analysis.

The validation process covered:

- Row counts and duplicate records
- Primary and foreign key consistency
- Missing values
- Invalid numeric values
- Timestamp inconsistencies
- Order delivery status
- Payment and review data quality

Canceled and unavailable orders were excluded from eligible sales calculations.

Some dataset limitations, missing values, and timestamp anomalies are documented in the `Documentation/` folder.

## Business Recommendations

The analysis identifies opportunities to:

- Improve customer retention through targeted campaigns.
- Investigate delayed deliveries and regional performance.
- Monitor high-performing product categories.
- Track seller-level performance.
- Maintain convenient payment options.
- Improve customer satisfaction by investigating delivery-related issues.
- Use customer segmentation to support targeted marketing.

## Project Outcome

This project demonstrates how PostgreSQL can be used to analyze a multi-table e-commerce dataset, investigate business problems, identify trends, segment customers, and communicate actionable findings.

The project is designed to demonstrate practical SQL skills and analytical thinking relevant to a Data Analyst role.
# Data Quality Assessment — Olist E-Commerce Dataset

## 1. Overview

A comprehensive data quality assessment was performed on the Olist Brazilian E-Commerce Public Dataset using PostgreSQL.

The purpose was to evaluate data completeness, uniqueness, referential integrity, numeric consistency, timestamp consistency, and geographic validity before conducting business analysis.

The database contains nine tables with a combined total of **1,550,922 records**.

## 2. Dataset Validation Summary

### 2.1 Table Record Counts

| Table | Total Records |
|---|---:|
| customers | 99,441 |
| sellers | 3,095 |
| products | 32,951 |
| category_translation | 71 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| geolocation | 1,000,163 |
| **Total** | **1,550,922** |

### 2.2 Validation Results

| Validation Area | Result |
|---|---|
| Primary keys | All primary and composite key checks passed |
| Foreign-key integrity | All transactional relationships matched |
| Missing values | Several missing values identified and assessed |
| Duplicate records | No duplicate transactional keys; exact geolocation duplicates found |
| Numeric consistency | Potential anomalies identified |
| Timestamp consistency | Some order timestamp anomalies identified |
| Review timestamps | All review answers occurred after creation |
| Geographic coordinates | All coordinates within valid ranges |
| Order statuses | Eight distinct statuses identified |

## 3. Key Data Quality Findings

### 3.1 Category Translation Gaps

- 610 products have missing category names.
- 13 products have category names without a corresponding English translation.
- These records were retained without modification.

### 3.2 Missing Order Timestamps

- 160 orders have missing approval timestamps.
- 2,965 orders have missing customer delivery timestamps.
- Eight orders marked as delivered have missing customer delivery timestamps.

Missing delivery dates are expected for many orders that have not been delivered. However, the eight delivered orders require attention.

### 3.3 Order Timestamp Inconsistencies

- 1,359 orders have carrier delivery timestamps earlier than approval timestamps.
- 23 orders have customer delivery timestamps earlier than carrier timestamps.
- No orders have approval timestamps earlier than purchase timestamps.
- No orders have customer delivery timestamps earlier than purchase timestamps.

These records were flagged as potential timestamp inconsistencies.

### 3.4 Review Records

- Total review records: 99,224.
- Distinct review IDs: 98,410.
- Review IDs repeat across different orders.
- The combination of `review_id` and `order_id` is unique.
- A composite primary key was therefore used.
- Missing review titles: 87,656.
- Missing review messages: 58,247.

Missing review comments were retained because written feedback is optional.

### 3.5 Geolocation Duplicates

- The geolocation table contains 1,000,163 records.
- Repeated ZIP prefixes are expected.
- Exact duplicate geographic records were identified.

No records were deleted.

### 3.6 Numeric Anomalies

The following potential issues were identified:

- 383 order items have zero freight value.
- Nine payment records have zero payment value.
- Two credit-card payment records have zero installments.
- Four products have zero recorded weight.
- Two products have missing values in each of the following measurement columns:
  - Product weight
  - Product length
  - Product height
  - Product width

These values were retained because they could represent incomplete source information or special business circumstances.

## 4. Delivery Performance Snapshot

Among delivered orders with recorded delivery dates:

| Delivery Result | Orders |
|---|---:|
| Delivered late | 7,826 |
| Delivered on time or early | 88,644 |
| Total with recorded delivery dates | 96,470 |

- Late delivery rate: approximately 8.11%.
- On-time or early delivery rate: approximately 91.89%.

Eight additional orders had delivered status but no recorded customer delivery timestamp.

## 5. Order Status Distribution

The dataset contains eight distinct order statuses:

- Delivered
- Shipped
- Canceled
- Unavailable
- Invoiced
- Processing
- Created
- Approved

These statuses are considered when defining the scope of business performance metrics.

## 6. Data Handling Decisions

The following principles were followed:

1. Original source records were preserved.
2. No records were deleted merely because they contained missing or unusual values.
3. Duplicate checks were performed using the appropriate primary and composite keys.
4. Missing values were assessed in the context of business meaning.
5. Potential anomalies were documented for consideration during analysis.
6. Analytical metrics account for relevant order statuses and differences in table granularity.

## 7. Conclusion

The dataset passed the primary-key and transactional referential-integrity checks. Several data quality issues were identified and documented.

The database is ready for business analysis, provided that relevant metric definitions account for order status, missing values, timestamp inconsistencies, and differences in table granularity.

All validation was performed using PostgreSQL.
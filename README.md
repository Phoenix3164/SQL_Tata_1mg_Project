# Tata 1mg – SQL Data Analytics Project (MySQL)

## Project Overview

This project is a SQL-based business analytics case study built around a simulated Tata 1mg business environment. It explores how SQL can be used to solve practical business problems across pharmacy operations, medicine delivery, diagnostics, customer behavior, and supply chain management.

The project follows a business-driven approach in which different departments raise analytical questions, and each problem is addressed using MySQL queries to extract relevant data, calculate performance metrics, and generate actionable business insights.

The project covers **8 business problems and their SQL solutions**, demonstrating the application of SQL in real-world analytical scenarios.

> **Disclaimer:** This project uses simulated data for educational purposes. It is not affiliated with or endorsed by Tata 1mg.

## Project Objectives

- Analyze order performance and revenue generation.
- Identify cities contributing the highest number of orders.
- Evaluate express medicine delivery performance.
- Compare product sales across geographical regions.
- Track weekly diagnostic booking trends.
- Identify product stock availability issues.
- Evaluate phlebotomist performance across cities.
- Analyze customer savings through generic medicine substitutions.

## Database Overview

The project uses a relational database named `tata1mg_db`, consisting of 9 interconnected tables.

### Database Tables

| Table | Description |
|---|---|
| cities | Stores city and geographical information |
| customers | Contains customer details and city references |
| products | Stores product information and categories |
| orders | Contains order transactions and delivery information |
| order_items | Stores individual items associated with orders |
| lab_tests | Contains diagnostic test information |
| phlebotomists | Stores phlebotomist details and city assignments |
| lab_bookings | Contains diagnostic booking and collection details |
| consultations | Stores customer consultation records |

### Database Relationships

The database uses primary keys and foreign keys to establish relationships between tables.

Key relationships include:
- Customers are associated with cities.
- Orders are associated with customers.
- Order items are associated with orders and products.
- Lab bookings are associated with customers, lab tests, and phlebotomists.
- Phlebotomists are associated with cities.
- Consultations are associated with customers.

These relationships enable multi-table queries and comprehensive business analysis.

## Business Problems & SQL Analysis

The project addresses eight analytical problems across different business functions.

### 1. Monthly Order Performance Analysis

**Business Problem:** Evaluate the overall business performance for October 2026.

**Analysis Performed:**
- Total number of orders.
- Number of delivered orders.
- Revenue generated from delivered orders.
- Average Order Value (AOV).

**Key SQL Concepts:**
- `COUNT()`
- `SUM()`
- `AVG()`
- `CASE WHEN`
- Date filtering

**Key Findings:**
- Total Orders: 1,800
- Delivered Orders: 1,658
- Revenue: ₹18,97,452
- Average Order Value: ₹1,144

Approximately 8% of October orders did not generate revenue due to cancellations or returns.

### 2. City-wise Order Distribution

**Business Problem:** Identify the top 10 cities based on order volume and calculate their percentage contribution to total orders.

**Analysis Performed:**
- Joined orders, customers, and cities.
- Calculated city-wise order counts.
- Used window functions to calculate percentage contribution.
- Ranked cities by order volume.

**Key SQL Concepts:**
- `INNER JOIN`
- `GROUP BY`
- `ORDER BY`
- `SUM() OVER()`
- Percentage calculations
- `LIMIT`

**Key Findings:**
- Delhi: 5,022 orders (16.74%)
- Bengaluru: 4,501 orders (15.00%)
- Mumbai: 3,929 orders (13.10%)
- Hyderabad: 2,451 orders (8.17%)
- Pune: 2,105 orders (7.02%)

Delhi, Bengaluru, and Mumbai collectively contribute approximately 45% of all orders.

### 3. Express Delivery Performance Analysis

**Business Problem:** Identify the percentage of express orders delivered after 60 minutes in each city.

**Analysis Performed:**
- Calculated delivery time using order and delivery timestamps.
- Filtered express delivery orders.
- Identified deliveries exceeding 60 minutes.
- Calculated city-wise delivery breach percentages.

**Key SQL Concepts:**
- Common Table Expressions (CTEs)
- `TIMESTAMPDIFF()`
- Conditional aggregation
- `SUM()`
- `GROUP BY`

**Key Findings:**
- Pune: 28.22% delivery breach rate.
- Delhi: 8.13%.
- Gurugram: 8.05%.
- Mumbai: 7.97%.
- Chennai: 7.56%.

Pune has a significantly higher delivery breach rate, indicating a city-specific operational issue.

### 4. Regional Sales Growth Analysis

**Business Problem:** Compare Fever & Cold product sales during September–October 2026 against the same period in 2025.

**Analysis Performed:**
- Filtered Fever & Cold product sales.
- Considered fulfilled items from delivered orders.
- Aggregated sales by region.
- Calculated year-over-year (YoY) growth.

**Key SQL Concepts:**
- Multiple table joins
- CTEs
- `CASE WHEN`
- `SUM()`
- `YEAR()`
- `MONTH()`
- Growth percentage calculations

**Key Findings:**

| Region | 2025 Sales | 2026 Sales | YoY Growth |
|---|---:|---:|---:|
| North | ₹38,345 | ₹76,098 | +98.5% |
| Central | ₹3,231 | ₹4,732 | +46.4% |
| West | ₹26,844 | ₹38,673 | +44.1% |
| South | ₹32,253 | ₹41,890 | +29.9% |
| East | ₹5,429 | ₹6,757 | +24.5% |

North India recorded the highest growth, with sales nearly doubling compared with the previous year.

### 5. Weekly Diagnostic Booking Trend Analysis

**Business Problem:** Track Fever Panel diagnostic bookings across cities and identify weeks with more than 50% growth compared with the previous week.

**Analysis Performed:**
- Aggregated diagnostic bookings by city and week.
- Calculated week-over-week (WoW) growth.
- Used previous-week booking counts for comparison.
- Identified significant increases in diagnostic demand.

**Key SQL Concepts:**
- `YEARWEEK()`
- `LAG()`
- Window Functions
- `PARTITION BY`
- CTEs
- Percentage growth calculations

**Key Findings:**
- Delhi recorded a 400% increase in bookings.
- Jaipur recorded a 466.7% increase in one week.
- Lucknow recorded a 1,400% increase in one week.

The analysis identified a geographical progression in diagnostic demand from Delhi to Jaipur and then Lucknow.

### 6. Product Stock Availability Analysis

**Business Problem:** Identify Fever & Cold products marked Out of Stock during September–October 2026 and determine the number of affected orders and units lost by city.

**Analysis Performed:**
- Identified out-of-stock order items.
- Joined product, order, customer, and city tables.
- Counted distinct affected orders.
- Calculated units lost.
- Filtered combinations with at least five affected orders.

**Key SQL Concepts:**
- Multiple table joins
- `COUNT(DISTINCT)`
- `SUM()`
- `GROUP BY`
- `HAVING`
- Date filtering

**Key Findings:**
- Hydrolyte ORS recorded 23 affected orders in Delhi.
- Koflin DX Syrup recorded 18 affected orders in Delhi.
- Feverol 650 recorded 17 affected orders in Delhi.
- Feverol 650 recorded 11 affected orders in Gurugram.

The analysis identified recurring stock availability issues in Delhi and Gurugram.

### 7. Phlebotomist Performance Analysis

**Business Problem:** Rank phlebotomists within each city based on completed sample collections, returning the top three ranks while including ties.

**Analysis Performed:**
- Calculated completed and missed collections.
- Aggregated performance by phlebotomist and city.
- Ranked employees within their respective cities.
- Included all employees sharing the top three ranks.

**Key SQL Concepts:**
- `DENSE_RANK()`
- `PARTITION BY`
- Window Functions
- CTEs
- Conditional aggregation

**Key Findings:**

Delhi's top performers included:

| Rank | Phlebotomist | Completed Collections |
|---|---|---:|
| 1 | Isha Khan | 248 |
| 2 | Ishaan Mehta | 239 |
| 2 | Meera Bhatia | 239 |
| 3 | Manish Malhotra | 234 |

`DENSE_RANK()` ensures that employees with equal performance receive the same rank without excluding anyone due to ties.

### 8. Generic Medicine Substitution & Customer Savings

**Business Problem:** Analyze how frequently customers switch to cheaper generic medicines and calculate the resulting savings across product categories.

**Analysis Performed:**
- Identified generic substitutions using `substituted_from_product_id`.
- Joined the products table twice to compare original and substituted products.
- Calculated the percentage of substituted items.
- Estimated total customer savings by category.

**Key SQL Concepts:**
- Self-Join
- `LEFT JOIN`
- Table Aliases
- `SUM()`
- Conditional calculations
- `GROUP BY`

**Key Findings:**

| Product Category | Switched Items (%) | Customer Savings |
|---|---:|---:|
| Diabetes | 17.71% | ₹2,75,292 |
| Digestive | 18.34% | ₹1,36,323 |
| Cardiac | 18.63% | ₹1,34,352 |
| Pain Relief | 17.90% | ₹1,33,134 |
| Fever & Cold | 14.87% | ₹98,808 |

Total customer savings across categories amounted to approximately **₹7,77,909**.

Diabetes products contributed the highest customer savings.

## Additional Analytical Challenges

The project also includes five additional SQL challenges for further exploration:

1. Identify the hour with the highest average express delivery time in Pune.
2. Determine which customer acquisition channel generates the highest average order value.
3. Identify diagnostic tests with the highest proportion of missed or rescheduled collections.
4. Find customers who purchased Diabetes medicines at least three times but placed no orders in October 2026.
5. Compare cancellation rates between Cash on Delivery (COD), UPI, and card payments.

These challenges provide opportunities to extend the existing analysis using additional SQL queries.

## Tools & Technologies

- MySQL
- SQL
- Relational Database Management
- MySQL Common Table Expressions (CTEs)
- SQL Joins
- Aggregate Functions
- Window Functions
- Conditional Aggregation
- Date and Time Functions

## Key Skills Demonstrated

- Data extraction and querying
- Data aggregation and summarization
- Multi-table relational analysis
- Business problem-solving
- Time-based trend analysis
- Ranking and comparative analysis
- Revenue and operational performance analysis
- Translating business requirements into SQL queries
- Deriving actionable insights from structured data

## Project Deliverable

The repository contains the project presentation documenting:
- Database schema and table relationships.
- Eight business problems.
- MySQL query solutions.
- Query outputs and analytical findings.
- Five additional SQL challenges.

## Conclusion

This project demonstrates how MySQL can be applied to solve business problems across multiple operational domains. By combining relational joins, aggregate functions, CTEs, and advanced window functions, the analysis transforms structured transactional data into meaningful insights.

It highlights the importance of SQL in understanding business performance, identifying operational inefficiencies, analyzing customer behavior, and supporting data-driven decision-making.

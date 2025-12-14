## Overview
This project demonstrates SQL data analysis skills using an e-commerce database built with SQLite. I designed a relational database, wrote complex queries, and extracted meaningful business insights.

## What I Built
- Created 4 normalized tables (customers, products, orders, order_items) with proper relationships
- Inserted 30+ sample records representing realistic e-commerce transactions
- Wrote 20+ SQL queries covering basic to advanced operations

## Key Features

**Database Operations:**
- SELECT, WHERE, ORDER BY for data retrieval
- GROUP BY and HAVING for aggregation
- INNER JOIN and LEFT JOIN for combining tables
- Subqueries for complex filtering
- Views for reusable reports
- Indexes for query optimization

**Business Metrics Calculated:**
- Average Revenue Per User: ₹14,008
- Total Revenue: ₹84,050
- Top customers by lifetime value
- Best-selling products by category
- Monthly sales trends

## Interview Questions Answered
1. WHERE vs HAVING differences
2. Types of SQL joins
3. Calculating average revenue per user
4. Subqueries usage
5. Query optimization techniques
6. Views in SQL
7. NULL value handling

## Technologies
- SQLite database
- DB Browser for SQLite
- SQL (DDL, DML, queries)

## Files
- `queries.sql` - Complete SQL code
- `interview_answers.md` - Detailed explanations
- `screenshots/` - Query outputs

## How to Run
**Option 1:** Visit [sqliteonline.com](https://sqliteonline.com), paste queries from `queries.sql`, and execute.

**Option 2:** Install DB Browser for SQLite, create a new database, and run the queries.

## Sample Query
```sql
SELECT 
    SUM(total_amount) / COUNT(DISTINCT customer_id) as avg_revenue_per_user
FROM orders
WHERE status = 'Completed';
```

## Author
[Maruthi] - Data Analyst Intern

---
*Completed as part of Data Analyst Internship Program*

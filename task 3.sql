-- Create and populate ecommerce database for SQLite

-- 1. Create tables
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT,
    email TEXT,
    signup_date TEXT,
    city TEXT
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date TEXT,
    amount REAL,
    status TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    name TEXT,
    category TEXT,
    price REAL
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2. Insert sample data
INSERT INTO customers VALUES 
(1, 'John Smith', 'john@email.com', '2023-01-15', 'New York'),
(2, 'Emma Wilson', 'emma@email.com', '2023-02-20', 'Los Angeles'),
(3, 'Mike Johnson', 'mike@email.com', '2023-03-10', 'Chicago'),
(4, 'Sarah Brown', 'sarah@email.com', '2023-01-25', 'Miami'),
(5, 'David Lee', 'david@email.com', '2023-04-05', 'Seattle'),
(6, 'Lisa Wang', 'lisa@email.com', '2023-02-28', 'Boston');

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics', 999.99),
(102, 'Smartphone', 'Electronics', 699.99),
(103, 'Headphones', 'Electronics', 149.99),
(104, 'T-Shirt', 'Clothing', 24.99),
(105, 'Jeans', 'Clothing', 59.99),
(106, 'Book', 'Books', 14.99);

INSERT INTO orders VALUES
(1001, 1, '2023-03-01', 1049.98, 'Delivered'),
(1002, 2, '2023-03-05', 149.99, 'Delivered'),
(1003, 3, '2023-03-10', 699.99, 'Processing'),
(1004, 1, '2023-03-15', 74.98, 'Delivered'),
(1005, 4, '2023-03-20', 299.97, 'Shipped'),
(1006, 5, '2023-03-25', 999.99, 'Processing'),
(1007, 2, '2023-03-28', 119.98, 'Delivered');

INSERT INTO order_items VALUES
(1, 1001, 101, 1),
(2, 1001, 103, 1),
(3, 1002, 103, 1),
(4, 1003, 102, 1),
(5, 1004, 104, 3),
(6, 1005, 103, 2),
(7, 1006, 101, 1),
(8, 1007, 105, 2);

-- 3. Create indexes for optimization
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_orders_amount ON orders(amount);
CREATE INDEX idx_customers_city ON customers(city);




SELECT * FROM customers 
WHERE signup_date >= '2023-02-01' 
ORDER BY name;

-- 2. WHERE vs HAVING demonstration
-- WHERE filters rows
SELECT customer_id, SUM(amount) as total_spent
FROM orders
WHERE status = 'Delivered'
GROUP BY customer_id;

-- HAVING filters groups
SELECT customer_id, SUM(amount) as total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(amount) > 500;

-- ========== JOIN QUERIES ==========

-- 3. INNER JOIN - Customers with their orders
SELECT 
    c.customer_id,
    c.name,
    c.email,
    o.order_id,
    o.order_date,
    o.amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC;

-- 4. LEFT JOIN - All customers with their orders (including those with no orders)
SELECT 
    c.customer_id,
    c.name,
    COUNT(o.order_id) as order_count,
    COALESCE(SUM(o.amount), 0) as total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- ========== SUBQUERIES ==========

-- 5. Subquery in WHERE clause
SELECT name, email 
FROM customers 
WHERE customer_id IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE amount > 200
);

-- 6. Subquery in SELECT clause
SELECT 
    c.name,
    c.city,
    (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) as order_count
FROM customers c;

-- ========== AGGREGATE FUNCTIONS ==========

-- 7. Basic aggregates
SELECT 
    COUNT(*) as total_customers,
    AVG(amount) as avg_order_value,
    SUM(amount) as total_revenue,
    MIN(amount) as min_order,
    MAX(amount) as max_order
FROM orders;

-- 8. Calculate Average Revenue Per User (ARPU)
SELECT 
    COUNT(DISTINCT customer_id) as active_customers,
    SUM(amount) as total_revenue,
    ROUND(SUM(amount) * 1.0 / COUNT(DISTINCT customer_id), 2) as ARPU
FROM orders;

-- ========== ADVANCED QUERIES ==========

-- 9. Group by with CASE statement
SELECT 
    CASE 
        WHEN amount < 100 THEN 'Small'
        WHEN amount BETWEEN 100 AND 500 THEN 'Medium'
        ELSE 'Large'
    END as order_size,
    COUNT(*) as order_count,
    SUM(amount) as total_amount
FROM orders
GROUP BY order_size
ORDER BY total_amount DESC;

-- 10. Date analysis by month
SELECT 
    STRFTIME('%Y-%m', order_date) as month,
    COUNT(*) as orders_count,
    SUM(amount) as monthly_revenue,
    AVG(amount) as avg_order_value
FROM orders
GROUP BY STRFTIME('%Y-%m', order_date)
ORDER BY month;

-- ========== VIEWS ==========

-- 11. Create a view for customer analytics
DROP VIEW IF EXISTS customer_analytics;

CREATE VIEW customer_analytics AS
SELECT 
    c.customer_id,
    c.name,
    c.city,
    c.signup_date,
    COUNT(o.order_id) as total_orders,
    COALESCE(SUM(o.amount), 0) as lifetime_value,
    COALESCE(AVG(o.amount), 0) as avg_order_value,
    MAX(o.order_date) as last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- Query the view
SELECT * FROM customer_analytics ORDER BY lifetime_value DESC;

-- ========== NULL HANDLING ==========

-- 12. Handling NULL values
SELECT 
    order_id,
    customer_id,
    amount,
    COALESCE(status, 'Unknown') as order_status,
    CASE 
        WHEN status IS NULL THEN 'Status Missing'
        ELSE status
    END as status_check
FROM orders;

-- ========== QUERY OPTIMIZATION DEMO ==========

-- 13. Show using indexes
-- Before index (commented out - for explanation)
-- SELECT * FROM orders WHERE amount > 500;

-- After index (already created in database setup)
SELECT * FROM orders WHERE amount > 500;

-- 14. Efficient query with LIMIT for testing
SELECT 
    c.name,
    o.order_date,
    o.amount,
    p.name as product_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.amount > 100
ORDER BY o.order_date DESC
LIMIT 10;  -- Use LIMIT for testing

-- ========== FINAL ANALYSIS QUERY ==========

-- 15. Comprehensive business analysis
SELECT 
    p.category,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    COUNT(oi.order_item_id) as items_sold,
    SUM(oi.quantity) as total_quantity,
    SUM(p.price * oi.quantity) as category_revenue,
    ROUND(AVG(p.price), 2) as avg_product_price
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.category
ORDER BY category_revenue DESC;SELECT * FROM customers 
WHERE signup_date >= '2023-02-01' 
ORDER BY name;

-- 2. WHERE vs HAVING demonstration
-- WHERE filters rows
SELECT customer_id, SUM(amount) as total_spent
FROM orders
WHERE status = 'Delivered'
GROUP BY customer_id;

-- HAVING filters groups
SELECT customer_id, SUM(amount) as total_spent
FROM orders
GROUP BY customer_id
HAVING SUM(amount) > 500;

-- ========== JOIN QUERIES ==========

-- 3. INNER JOIN - Customers with their orders
SELECT 
    c.customer_id,
    c.name,
    c.email,
    o.order_id,
    o.order_date,
    o.amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC;

-- 4. LEFT JOIN - All customers with their orders (including those with no orders)
SELECT 
    c.customer_id,
    c.name,
    COUNT(o.order_id) as order_count,
    COALESCE(SUM(o.amount), 0) as total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- ========== SUBQUERIES ==========

-- 5. Subquery in WHERE clause
SELECT name, email 
FROM customers 
WHERE customer_id IN (
    SELECT DISTINCT customer_id 
    FROM orders 
    WHERE amount > 200
);

-- 6. Subquery in SELECT clause
SELECT 
    c.name,
    c.city,
    (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) as order_count
FROM customers c;

-- ========== AGGREGATE FUNCTIONS ==========

-- 7. Basic aggregates
SELECT 
    COUNT(*) as total_customers,
    AVG(amount) as avg_order_value,
    SUM(amount) as total_revenue,
    MIN(amount) as min_order,
    MAX(amount) as max_order
FROM orders;

-- 8. Calculate Average Revenue Per User (ARPU)
SELECT 
    COUNT(DISTINCT customer_id) as active_customers,
    SUM(amount) as total_revenue,
    ROUND(SUM(amount) * 1.0 / COUNT(DISTINCT customer_id), 2) as ARPU
FROM orders;

-- ========== ADVANCED QUERIES ==========

-- 9. Group by with CASE statement
SELECT 
    CASE 
        WHEN amount < 100 THEN 'Small'
        WHEN amount BETWEEN 100 AND 500 THEN 'Medium'
        ELSE 'Large'
    END as order_size,
    COUNT(*) as order_count,
    SUM(amount) as total_amount
FROM orders
GROUP BY order_size
ORDER BY total_amount DESC;

-- 10. Date analysis by month
SELECT 
    STRFTIME('%Y-%m', order_date) as month,
    COUNT(*) as orders_count,
    SUM(amount) as monthly_revenue,
    AVG(amount) as avg_order_value
FROM orders
GROUP BY STRFTIME('%Y-%m', order_date)
ORDER BY month;

-- ========== VIEWS ==========

-- 11. Create a view for customer analytics
DROP VIEW IF EXISTS customer_analytics;

CREATE VIEW customer_analytics AS
SELECT 
    c.customer_id,
    c.name,
    c.city,
    c.signup_date,
    COUNT(o.order_id) as total_orders,
    COALESCE(SUM(o.amount), 0) as lifetime_value,
    COALESCE(AVG(o.amount), 0) as avg_order_value,
    MAX(o.order_date) as last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- Query the view
SELECT * FROM customer_analytics ORDER BY lifetime_value DESC;

-- ========== NULL HANDLING ==========

-- 12. Handling NULL values
SELECT 
    order_id,
    customer_id,
    amount,
    COALESCE(status, 'Unknown') as order_status,
    CASE 
        WHEN status IS NULL THEN 'Status Missing'
        ELSE status
    END as status_check
FROM orders;

-- ========== QUERY OPTIMIZATION DEMO ==========

-- 13. Show using indexes
-- Before index (commented out - for explanation)
-- SELECT * FROM orders WHERE amount > 500;

-- After index (already created in database setup)
SELECT * FROM orders WHERE amount > 500;

-- 14. Efficient query with LIMIT for testing
SELECT 
    c.name,
    o.order_date,
    o.amount,
    p.name as product_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.amount > 100
ORDER BY o.order_date DESC
LIMIT 10;  -- Use LIMIT for testing

-- ========== FINAL ANALYSIS QUERY ==========

-- 15. Comprehensive business analysis
SELECT 
    p.category,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    COUNT(oi.order_item_id) as items_sold,
    SUM(oi.quantity) as total_quantity,
    SUM(p.price * oi.quantity) as category_revenue,
    ROUND(AVG(p.price), 2) as avg_product_price
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.category
ORDER BY category_revenue DESC;





-- ARPU = Total Revenue / Number of Active Users
SELECT 
    ROUND(SUM(amount) * 1.0 / COUNT(DISTINCT customer_id), 2) as ARPU
FROM orders;





CREATE VIEW customer_summary AS
SELECT customer_id, name, COUNT(order_id) as order_count
FROM customers 
LEFT JOIN orders USING(customer_id)
GROUP BY customer_id;
-- ==================================================
-- BLINKIT BUSINESS INTELLIGENCE PROJECT
-- COMPLETE SQL ANALYTICS PROJECT
-- ==================================================


-- ==================================================
-- 1. DATABASE SETUP & DATA EXPLORATION
-- ==================================================

CREATE DATABASE blinkit;
USE blinkit;

SHOW TABLES;

-- Explore Orders Table
SELECT *
FROM blinkit_orders
LIMIT 5;

-- Explore Customers Table
SELECT *
FROM blinkit_customers
LIMIT 5;

-- Explore Products Table
SELECT *
FROM blinkit_products
LIMIT 5;

-- Explore Order Items Table
SELECT *
FROM blinkit_order_items
LIMIT 5;

-- Explore Customer Feedback Table
SELECT *
FROM blinkit_customer_feedback
LIMIT 5;

-- Explore Inventory Tables
SELECT *
FROM blinkit_inventory
LIMIT 5;

SELECT *
FROM blinkit_inventorynew
LIMIT 5;



-- ==================================================
-- 2. REVENUE ANALYTICS
-- ==================================================

-- Total Revenue by Payment Method
SELECT 
payment_method AS payment_mode,
SUM(order_total) AS revenue
FROM blinkit_orders
GROUP BY payment_mode
ORDER BY revenue DESC;


-- High Value Orders Count
SELECT 
COUNT(*) AS high_value_orders
FROM blinkit_orders
WHERE order_total > 3000;



-- Premium Orders by City
SELECT 
c.area,
COUNT(*) AS premium_orders,
SUM(o.order_total) AS premium_revenue
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
WHERE o.order_total > 3000
GROUP BY c.area
ORDER BY premium_revenue DESC;



-- Premium Orders Payment Analysis
SELECT 
payment_method,
COUNT(*) AS total_orders,
SUM(order_total) AS revenue
FROM blinkit_orders
WHERE order_total > 3000
GROUP BY payment_method
ORDER BY revenue DESC;



-- Order Categorization
SELECT 
order_id,
order_total,
CASE
WHEN order_total > 3000 THEN 'High Value'
ELSE 'Normal'
END AS order_category
FROM blinkit_orders;



-- ==================================================
-- 3. CUSTOMER ANALYTICS
-- ==================================================

-- Top Customers by Spending
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY total_spent DESC
LIMIT 10;



-- Repeat Customers
SELECT 
c.customer_name,
COUNT(o.order_id) AS total_orders,
SUM(o.order_total) AS total_spent
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;



-- Customers Without Orders
SELECT 
c.customer_name,
c.customer_id
FROM blinkit_customers c
LEFT JOIN blinkit_orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;



-- Customer Segmentation
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent,
CASE
WHEN SUM(o.order_total) >= 10000
THEN 'Premium Customer'
WHEN SUM(o.order_total) BETWEEN 5000 AND 9999
THEN 'Mid-Level Customer'
ELSE 'Low Value Customer'
END AS customer_segment
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY total_spent DESC;



-- ==================================================
-- 4. ADVANCED CUSTOMER ANALYTICS
-- WINDOW FUNCTIONS
-- ==================================================

-- ROW_NUMBER()
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent,
ROW_NUMBER() OVER(
ORDER BY SUM(o.order_total) DESC
) AS row_num
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name;


-- RANK()
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent,
RANK() OVER(
ORDER BY SUM(o.order_total) DESC
) AS customer_rank
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name;



-- DENSE_RANK()
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent,
DENSE_RANK() OVER(
ORDER BY SUM(o.order_total) DESC
) AS dense_ranks
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name;



-- Top 5 Customers using CTE
WITH customer_spending AS (
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent,
DENSE_RANK() OVER(
ORDER BY SUM(o.order_total) DESC
) AS customer_rank
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name
)
SELECT *
FROM customer_spending
WHERE customer_rank <= 5;



-- ==================================================
-- 5. PRODUCT ANALYTICS
-- ==================================================

-- Top Revenue Generating Products
SELECT 
p.product_name,
p.category,
SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM blinkit_order_items oi
INNER JOIN blinkit_products p
ON oi.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY total_revenue DESC;



-- Category Wise Revenue
SELECT 
p.category,
SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM blinkit_order_items oi
INNER JOIN blinkit_products p
ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;



-- Top Products within Each Category
SELECT *
FROM (
SELECT 
p.category,
p.product_name,
SUM(oi.quantity * oi.unit_price) AS total_revenue,
DENSE_RANK() OVER(
PARTITION BY p.category
ORDER BY SUM(oi.quantity * oi.unit_price) DESC
) AS product_rank
FROM blinkit_order_items oi
INNER JOIN blinkit_products p
ON oi.product_id = p.product_id
GROUP BY p.category, p.product_name
) ranked_products
WHERE product_rank <= 3;



-- ==================================================
-- 6. INVENTORY ANALYTICS
-- ==================================================

-- Highest Damaged Products
SELECT 
p.product_name,
SUM(i.damaged_stock) AS total_damaged_stock
FROM blinkit_inventory i
INNER JOIN blinkit_products p
ON i.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_damaged_stock DESC;



-- Lowest Stock Products
SELECT 
p.product_name,
SUM(i.stock_received) AS total_stock_received
FROM blinkit_inventory i
INNER JOIN blinkit_products p
ON i.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_stock_received ASC;



-- Inventory Risk Classification
SELECT 
product_id,
stock_received,
damaged_stock,
CASE
WHEN damaged_stock >= 3 
THEN 'High Damage Risk'
WHEN damaged_stock BETWEEN 1 AND 2
THEN 'Moderate Damage'
ELSE 'Safe'
END AS inventory_risk
FROM blinkit_inventory;



-- ==================================================
-- 7. CUSTOMER EXPERIENCE ANALYTICS
-- ==================================================

-- Customers Giving Poor Ratings
SELECT 
c.customer_name,
f.rating,
f.feedback_text
FROM blinkit_customer_feedback f
INNER JOIN blinkit_customers c
ON f.customer_id = c.customer_id
WHERE f.rating <= 2;



-- Average Customer Rating KPI
SELECT 
AVG(rating) AS average_customer_rating
FROM blinkit_customer_feedback;



-- ==================================================
-- 8. DELIVERY ANALYTICS
-- ==================================================

-- Delivery Impact on Ratings
SELECT 
d.delivery_status,
AVG(f.rating) AS average_rating
FROM blinkit_delivery_performance d
INNER JOIN blinkit_customer_feedback f
ON d.order_id = f.order_id
GROUP BY d.delivery_status;



-- ==================================================
-- 9. TREND ANALYTICS
-- ==================================================

-- Monthly Revenue Trend
SELECT 
MONTH(order_date) AS month_number,
SUM(order_total) AS monthly_revenue
FROM blinkit_orders
GROUP BY MONTH(order_date)
ORDER BY month_number;



-- Daily Revenue vs Previous Day

SELECT 
DATE(order_date) AS order_day,
SUM(order_total) AS daily_revenue,
LAG(SUM(order_total)) OVER(
ORDER BY DATE(order_date)
) AS previous_day_revenue
FROM blinkit_orders
GROUP BY DATE(order_date);



-- Daily Growth / Decline Analysis
WITH daily_sales AS (
SELECT 
DATE(order_date) AS order_day,
SUM(order_total) AS daily_revenue,
LAG(SUM(order_total)) OVER(
ORDER BY DATE(order_date)
) AS previous_day_revenue
FROM blinkit_orders
GROUP BY DATE(order_date)
)
SELECT *,
CASE
WHEN daily_revenue > previous_day_revenue
THEN 'Growth'
WHEN daily_revenue < previous_day_revenue
THEN 'Decline'
ELSE 'No Change'
END AS trend
FROM daily_sales;



-- ==================================================
-- 10. ADDITIONAL PROFESSIONAL ANALYTICS
-- ==================================================

-- Top 10 Highest Revenue Orders
SELECT 
order_id,
customer_id,
order_total
FROM blinkit_orders
ORDER BY order_total DESC
LIMIT 10;



-- Average Order Value
SELECT 
AVG(order_total) AS average_order_value
FROM blinkit_orders;



-- Total Revenue KPI
SELECT 
SUM(order_total) AS total_revenue
FROM blinkit_orders;



-- Total Orders KPI
SELECT 
COUNT(order_id) AS total_orders
FROM blinkit_orders;



-- Revenue by Delivery Status
SELECT 
delivery_status,
SUM(order_total) AS total_revenue
FROM blinkit_orders
GROUP BY delivery_status;



-- Top Performing Categories by Quantity Sold
SELECT 
p.category,
SUM(oi.quantity) AS total_quantity_sold
FROM blinkit_order_items oi
INNER JOIN blinkit_products p
ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_quantity_sold DESC;



-- Most Frequently Ordered Products
SELECT 
p.product_name,
COUNT(oi.order_id) AS total_times_ordered
FROM blinkit_order_items oi
INNER JOIN blinkit_products p
ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_times_ordered DESC;



-- Monthly Order Volume
SELECT 
MONTH(order_date) AS month_number,
COUNT(order_id) AS total_orders
FROM blinkit_orders
GROUP BY MONTH(order_date)
ORDER BY month_number;



-- Customer Lifetime Value Approximation
SELECT 
c.customer_name,
COUNT(o.order_id) AS total_orders,
SUM(o.order_total) AS lifetime_value
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY lifetime_value DESC;



-- Delayed Delivery Analysis
SELECT 
delivery_status,
COUNT(*) AS total_deliveries
FROM blinkit_delivery_performance
GROUP BY delivery_status;



-- Average Revenue per Customer Segment
WITH customer_segments AS (
SELECT 
c.customer_name,
SUM(o.order_total) AS total_spent,
CASE
WHEN SUM(o.order_total) >= 10000
THEN 'Premium Customer'
WHEN SUM(o.order_total) BETWEEN 5000 AND 9999
THEN 'Mid-Level Customer'
ELSE 'Low Value Customer'
END AS customer_segment
FROM blinkit_orders o
INNER JOIN blinkit_customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_name
)
SELECT 
customer_segment,
AVG(total_spent) AS avg_customer_spending
FROM customer_segments
GROUP BY customer_segment;
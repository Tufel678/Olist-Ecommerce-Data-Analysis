###### LOAD DATASET USING INFILE METHOD #########################

SHOW VARIABLES
LIKE 'local_infile';
SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'secure_file_priv';


CREATE DATABASE olist_ecommerce;
USE olist_ecommerce;

CREATE TABLE customers (                                               -- Customers Tables--
      customer_id VARCHAR(50),
      customer_unique_id VARCHAR(50),
      customer_zip_code_prefix VARCHAR(5),
      customer_city VARCHAR(100),
      customer_state VARCHAR(2)
);

SHOW TABLES;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customers_clean.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM customers;

CREATE TABLE orders  (                                                      -- Orders Tables--
      order_id VARCHAR(50),
      customer_id VARCHAR(50),
      order_status VARCHAR(50),
      order_purchase_timestamp DATETIME,
      order_approved_at DATETIME,
      order_delivered_carrier_date DATETIME,
      order_delivered_customer_date DATETIME,
      order_estimated_delivery_date DATETIME      
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders_clean.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS ;

SELECT COUNT(*) FROM orders;

SELECT
     COUNT(*) AS total_orders,
     SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_dates,
     
     SUM(order_delivered_customer_date IS NULL) AS missing_delivery_dates
     FROM orders;
     
CREATE TABLE order_item (                                                         -- Order_items Tables--
	order_id VARCHAR(50),
    order_item INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10, 2),
    frieght_value DECIMAL(10, 2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders_item_clean.csv'
INTO TABLE order_item
FIELDS TERMINATED BY ','
ENCLOSED BY  '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM order_item;

CREATE TABLE payments (                                                          -- Payments Tables--
     order_id VARCHAR(50),
     payment_sequential INT,
     payment_type VARCHAR(30),
     payment_installments INT,
     payment_value DECIMAL(12, 2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/payment_clean.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM payments;

CREATE TABLE reviews (                                                              -- Reviews Tables
     review_id VARCHAR(50),
     order_id VARCHAR(50),
     review_score INT,
     review_comment_title TEXT,
     review_comment_message TEXT,
     review_creation_date DATETIME,
     review_answer_timestamp DATETIME
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/review_clean.csv'
INTO TABLE reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM reviews;

CREATE TABLE products (                                                                        -- Products Tables
     product_id VARCHAR(50),
     product_category_name VARCHAR(100),
     product_name_lenght INT,
     product_description_lenght INT,
     product_photos_qty INT,
     product_weight_g INT,
     product_length_cm INT,
     product_height_cm INT,
     product_width_cm INT
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products_clean.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM products;

CREATE TABLE sellers (                                                                        -- Sellers Tables--
     seller_id VARCHAR(50),
     seller_zip_code_prefix VARCHAR(50),
     seller_city VARCHAR(100),
     seller_state VARCHAR(2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sellers_clean.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM sellers;

CREATE TABLE category_translation (                                                                   -- Category Translation
     product_category_name VARCHAR(100),
     product_category_name_english VARCHAR(100)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/category_translation_clean.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM category_translation;

CREATE TABLE geolocation (                                                                         -- Geolocation Tabels--
     geolocation_zip_code_prefix VARCHAR(5),
     geolocation_lat DOUBLE,
     geolocation_lng DOUBLE,
     geolocation_city VARCHAR(100),
     geolocation_state VARCHAR(2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/geolocation_clean.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM geolocation;

## ---------------------------------------------------- Analysis---------------------------------------------------------------------------------##


## Find the total orders

SELECT 
     COUNT(DISTINCT order_id) AS total_orders
FROM orders;

## Check order status

SELECT
	order_status,
	COUNT(*) AS total_orders
 FROM orders
 GROUP BY order_status
 ORDER BY total_orders DESC;
 
 ## Order status in percent
 
 SELECT
     order_status,
     COUNT(*) AS total_orders,
     ROUND(COUNT(*) * 100.0 / (SELECT
                                 COUNT(*) FROM orders), 2) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;      

## Find Total Revenue

SELECT
    ROUND(SUM(payment_value), 2) AS total_revenue
FROM payments;

## Payment Method Analysis

SELECT 
	payment_type,
	COUNT(*) AS total_payments,
	ROUND(SUM(payment_value), 2) AS total_revenue
FROM payments
GROUP BY payment_type
ORDER BY total_revenue DESC;

## Monthly Revenue Analysis

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    ROUND(SUM(p.payment_value), 2) AS monthly_revenue
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY month
ORDER BY month;
    
## Top Product Categories by Revenue

SELECT
	COALESCE(ct.product_category_name_english, p.product_category_name) AS product_category,
    ROUND(SUM(oi.price), 2) AS  total_revenue
FROM order_item oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
	ON p.product_category_name = ct.product_category_name
GROUP BY product_category
ORDER BY total_revenue DESC
LIMIT 10;    

## Top 10 Selles by Revenue

SELECT 
	seller_id,
    ROUND(SUM(price), 2) AS total_revenue
FROM order_item
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;    

## Customer State-wise Orders

SELECT
    c.customer_state,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC;

## Order Delivery Performance

SELECT 
    ROUND(
        AVG(DATEDIFF(
 order_delivered_customer_date,
 order_purchase_timestamp)),2) AS avg_delivery_days
 FROM orders
 WHERE order_status = 'delivered';
 
 ## Late VS Early Analysis
 
 SELECT
    CASE
        WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 'Late'
        WHEN order_delivered_customer_date < order_estimated_delivery_date
            THEN 'Early'
        ELSE 'On Time'
    END AS delivery_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
GROUP BY delivery_status
ORDER BY total_orders DESC;

## Average Review Score

SELECT 
    ROUND(AVG(review_score), 2) AS average_review_score,
	COUNT(*) as total_reviews
FROM reviews; 

## Review Score Distribution

SELECT 
    review_score,
    COUNT(*) AS total_reviews
FROM reviews
GROUP BY review_score
ORDER BY review_score;

## Top 10 Cities by Customer Count

SELECT
	customer_city,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
GROUP BY customer_city
ORDER BY total_customers DESC
LIMIT 10;

## Average Order VALUE (AOV)

SELECT 
    ROUND(SUM(payment_value) /
    COUNT(DISTINCT order_id), 2) AS average_order_value
FROM payments;

## Average Frieght Cost
    
SELECT 
    ROUND(SUM(frieght_value) /
    COUNT(DISTINCT order_id), 2) AS average_frieght_per_order
FROM order_item;

## Payment Installments

SELECT 
    payment_installments,
    COUNT(*) AS total_payments
FROM payments
GROUP BY payment_installments
ORDER BY total_payments DESC;

## Order Cancellation Rate

SELECT
    COUNT(CASE WHEN order_status = 'canceled' THEN 1 END)
        AS canceled_orders,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(CASE WHEN order_status = 'canceled' THEN 1 END)
        * 100.0 / COUNT(*), 2
    ) AS cancellation_rate
FROM orders;     
    
## Delivered Order Percentage

SELECT
    COUNT(CASE WHEN order_status = 'delivered' THEN 1 END)
        AS delivered_orders,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(CASE WHEN order_status = 'delivered' THEN 1 END)
        * 100.0 / COUNT(*), 2
    ) AS delivery_rate
FROM orders;    
    
    
    
    
    
    
    
    
    
    
    
    

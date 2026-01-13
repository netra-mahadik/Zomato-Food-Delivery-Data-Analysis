CREATE DATABASE zomato;
use zomato;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone BIGINT UNIQUE NOT NULL,
    location VARCHAR(150) NOT NULL,
    signup_date DATE NOT NULL,
    is_premium BOOLEAN DEFAULT FALSE,
    preferred_cuisine VARCHAR(50) DEFAULT 'Indian',
    total_orders INT DEFAULT 0,
    average_rating DECIMAL(3,2) NOT NULL,
    CHECK (average_rating >= 0.0 AND average_rating <= 5.00)
);

CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    cuisine_type VARCHAR(50) NOT NULL,
    location VARCHAR(150) NOT NULL,
    owner_name VARCHAR(100) NOT NULL,
    average_delivery_time INT NOT NULL,
    contact_number BIGINT UNIQUE NOT NULL,
    rating DECIMAL(3,2) NOT NULL,
    total_orders INT DEFAULT 0,
    is_active BOOLEAN DEFAULT FALSE,
    CHECK (average_delivery_time >= 0),
    CHECK (rating >= 0.00 AND rating <= 5.00)
);

CREATE TABLE order_details (
    order_id INT PRIMARY KEY,
    customer_id INT,
    restaurant_id INT,
    order_date VARCHAR(30) NOT NULL,
    delivery_time VARCHAR(30) NOT NULL,
    status VARCHAR(25) DEFAULT 'Pending',
    total_amount DECIMAL(10,2) NOT NULL,
    payment_mode VARCHAR(25) NOT NULL,
    discount_applied DECIMAL(6,2) NOT NULL,
    feedback_rating DECIMAL(3,2) NOT NULL,
    CHECK (total_amount > 0 AND discount_applied > 0),
    CHECK (feedback_rating >= 0.00 AND feedback_rating <= 5.00),
	FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants (restaurant_id)
);

CREATE TABLE delivery_persons (
    delivery_person_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact_number BIGINT UNIQUE NOT NULL,
    vehicle_type VARCHAR(50) NOT NULL,
    total_deliveries INT NOT NULL,
	average_rating DECIMAL(3,2) NOT NULL,
    location VARCHAR(150) NOT NULL,
    CHECK (average_rating >= 0.0 AND average_rating <= 5.00)
);

CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY,
    order_id INT,
    delivery_person_id INT,
    delivery_status VARCHAR(25) NOT NULL,
    distance DECIMAL(4,2) NOT NULL,
    delivery_time INT NOT NULL,
	estimated_time INT NOT NULL,
    delivery_fee DECIMAL(4,2) NOT NULL,
    vehicle_type VARCHAR(50) NOT NULL,
    CHECK (delivery_time > 0 AND estimated_time > 0),
	FOREIGN KEY (order_id) REFERENCES order_details (order_id),
    FOREIGN KEY (delivery_person_id) REFERENCES delivery_persons (delivery_person_id)
);

SELECT * FROM customers;
SELECT * FROM restaurants;
SELECT * FROM order_details;
SELECT * FROM delivery_persons;
SELECT * FROM deliveries;

# Total Customers and Premium Users
SELECT COUNT(*) AS total_customers, SUM(is_premium) AS premium_customers 
FROM customers;

# Top 5 Customers by Total Spending
SELECT c.name, SUM(o.total_amount) AS total_spent 
FROM customers c 
JOIN order_details o 
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC
LIMIT 5;

# Count the number of customers who prefer each cuisine type.
SELECT preferred_cuisine, COUNT(*) AS customer_count 
FROM customers 
GROUP BY preferred_cuisine 
ORDER BY customer_count DESC;

# Total number of orders placed
SELECT COUNT(*) AS total_orders_placed 
FROM order_details;

# Average order value
SELECT AVG(total_amount) AS average_order_value 
FROM order_details;

# Number of orders by status
SELECT status AS order_status, count(*) AS order_count 
FROM order_details
GROUP BY status;

# Top 5 highest-rated restaurants
SELECT name, rating FROM restaurants
ORDER BY rating DESC
LIMIT 5;

# Find all Cafes
SELECT name FROM restaurants
WHERE name LIKE '%Cafe%';

# 5 restaurants with highest total orders (5 Most popular restaurant)
SELECT r.name, COUNT(od.order_id) AS total_orders
FROM restaurants r
INNER JOIN order_details od
ON r.restaurant_id = od.restaurant_id
GROUP BY r.restaurant_id
ORDER BY total_orders DESC
LIMIT 5;

# Top 3 restaurants with the highest revenue
SELECT r.name, SUM(o.total_amount) AS total_revenue
FROM order_details o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
GROUP BY r.name
ORDER BY total_revenue DESC
LIMIT 3;

# Customers who placed more than 5 orders
SELECT c.customer_id, c.name, COUNT(od.order_id) AS order_count 
FROM customers c 
LEFT JOIN order_details od 
ON c.customer_id = od.customer_id 
GROUP BY c.customer_id 
HAVING COUNT(od.order_id) > 5;

# Customers who have never given a rating for any of their orders.
SELECT customer_id, name
FROM customers 
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM order_details
    WHERE feedback_rating IS NOT NULL
);

# Classify restaurants based on their rating: "Excellent" for ratings above 4, "Good" for ratings between 3 and 4, and "Average" for ratings below 3.
SELECT name, rating,
CASE
	WHEN rating > 4 THEN 'Excellent'
	WHEN rating BETWEEN 3 AND 4 THEN 'Good'
	ELSE 'Average'
	END AS rating_category
FROM restaurants 
LIMIT 10;

# Find the delivery person who has the highest and lowest average rating
SELECT name, average_rating
FROM delivery_persons
WHERE average_rating = (SELECT MAX(average_rating) FROM delivery_persons)
OR average_rating = (SELECT MIN(average_rating) FROM delivery_persons);

# Most common payment mode used by customers
SELECT payment_mode, COUNT(*) AS frequency
FROM order_details
GROUP BY payment_mode
ORDER BY frequency DESC
LIMIT 1;

# Average delivery time taken by each vehicle
SELECT dp.vehicle_type, AVG(d.delivery_time) AS avg_delivery_time
FROM deliveries d
JOIN delivery_persons dp 
ON d.delivery_person_id = dp.delivery_person_id
GROUP BY dp.vehicle_type;

# List restaurants with more than 2500 total orders and a rating less than 3.5
SELECT r.name, r.total_orders, r.rating
FROM restaurants r
WHERE r.total_orders > 2500 AND r.rating < 3.5;


SELECT c.customer_id, c.name, COUNT(od.order_id) AS order_count
FROM customers c
LEFT JOIN order_details od
ON c.customer_id = od.customer_id
GROUP BY c.customer_id
HAVING COUNT(od.order_id) > 5;

# Identify customers who have never given a feedback rating of less than 4
SELECT c.customer_id, c.name
FROM customers c
WHERE c.customer_id IN (
    SELECT o.customer_id
    FROM order_details o
    GROUP BY o.customer_id
    HAVING MIN(o.feedback_rating) >= 4
);


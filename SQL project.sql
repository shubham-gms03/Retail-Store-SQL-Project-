create database mini_project;

use mini_project;

CREATE TABLE customers ( 
    customer_id INT PRIMARY KEY AUTO_INCREMENT, 
    name VARCHAR(100) NOT NULL, 
    email VARCHAR(100) NOT NULL UNIQUE, 
    phone VARCHAR(15), 
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP 
); 

CREATE TABLE products ( 
    product_id INT PRIMARY KEY AUTO_INCREMENT, 
    name VARCHAR(100) NOT NULL, 
    category VARCHAR(50) NOT NULL, 
    price DECIMAL(10,2) NOT NULL, 
    stock_quantity INT NOT NULL DEFAULT 0, 
    added_on DATETIME DEFAULT CURRENT_TIMESTAMP 
); 

CREATE TABLE orders ( 
    order_id INT PRIMARY KEY AUTO_INCREMENT, 
    customer_id INT, 
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
    status VARCHAR(20) DEFAULT 'Pending', 
    total_amount DECIMAL(10,2), 
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
); 

CREATE TABLE order_items ( 
    order_item_id INT PRIMARY KEY AUTO_INCREMENT, 
    order_id INT, 
    product_id INT, 
    quantity INT NOT NULL CHECK (quantity > 0), 
    item_price DECIMAL(10,2) NOT NULL, 
    FOREIGN KEY (order_id) REFERENCES orders(order_id), 
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
); 

CREATE TABLE payments ( 
    payment_id INT PRIMARY KEY AUTO_INCREMENT, 
    order_id INT, 
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
    amount_paid DECIMAL(10,2) NOT NULL CHECK (amount_paid > 0), 
    method VARCHAR(20) NOT NULL, 
    FOREIGN KEY (order_id) REFERENCES orders(order_id) 
); 

CREATE TABLE product_reviews ( 
review_id INT PRIMARY KEY AUTO_INCREMENT, 
product_id INT, 
customer_id INT, 
rating INT NOT NULL, 
review_text TEXT, 
review_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
FOREIGN KEY (product_id) REFERENCES products(product_id), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
);

select * from product_reviews;
select * from customers;
select * from order_items;
select * from payments;
select * from products;
select * from orders;

-- 1. Retrieve customer names and emails for email marketing --

select name,email from customers;

-- The product manager may want to review all product listings in one go.-- 

select * from products;

-- 3 List all unique product categories 

select distinct category from products;

-- 4. Show all products priced above ₹1,000 

select * from products where price>1000;

-- 5. Display products within a mid-range price bracket (₹2,000 to ₹5,000) 

select * from products where price between 2000 and 5000;

-- 6. Fetch data for specific customer IDs (e.g., from loyalty program list) 
 
 select * from customers where customer_id in ( 3,6,9);
 
-- 7. Identify customers whose names start with the letter ‘A’ 

select * from customers where name like "A%";
 
-- 8. List electronics products priced under ₹3,000 

 SELECT * FROM PRODUCTS WHERE PRICE <3000 AND CATEGORY = "ELECTRONICS" ;
  
-- 9. Display product names and prices in descending order of price 

SELECT NAME,PRICE FROM PRODUCTS ORDER BY PRICE DESC ;

-- 10. Display product names and prices, sorted by price and then by name 

SELECT NAME, PRICE FROM PRODUCTS ORDER BY PRICE DESC,NAME ASC;

-- 1. Retrieve orders where customer information is missing (possibly due to data migration or 
-- deletion)

select * from orders where customer_id is null;

-- 2. Display customer names and emails using column aliases for frontend readability 
-- Useful for feeding into frontend displays or report headings that require user-friendly labels. 

select name as customer_name , email as customer_email from customers;

-- 3. Calculate total value per item ordered by multiplying quantity and item price 
-- This can help generate per-line item bill details or invoice breakdowns. 

select order_id, quantity,item_price,(quantity * item_price ) as total_value from order_items;

-- 4. Combine customer name and phone number in a single column 
-- Used to show brief customer summaries or contact lists.

SELECT name, phone, CONCAT(name, ' (', phone, ')') AS contact_summary
FROM customers;

-- 5. Extract only the date part from order timestamps for date-wise reporting 
--  Helps group or filter orders by date without considering time. 

select order_id, date(order_date) as order_day from orders;

-- 6. List products that do not have any stock left 
-- This helps the inventory team identify out-of-stock items. 

select * from products where stock_quantity = 0 ;

-- 1. Count the total number of orders placed 
-- Used by business managers to track order volume over time. 

select count(*) as total_orders from orders;

-- 2. Calculate the total revenue collected from all orders 
-- This gives the overall sales value. 

select sum(total_amount) as total_revenue from orders;

-- 3. Calculate the average order value 
-- Used for understanding customer spending patterns. 

select avg( total_amount) as avg_order_value from orders;

-- 4. Count the number of customers who have placed at least one order 
-- This identifies active customers.

select count( distinct customer_id) as active_customer from orders;

-- 5. Find the number of orders placed by each customer 
-- Helpful for identifying top or repeat customers. 

select customer_id ,count(*) as order_placed from orders group by customer_id;

-- 6. Find total sales amount made by each customer
 
 select customer_id ,sum(total_amount) as total_sales from orders group by customer_id;
 

-- 7. List the number of products sold per category 
-- This helps category managers assess performance by department.

select category,sum(stock_quantity) as total_sold from products group by category; 

-- 8. Find the average item price per category 
-- Useful to compare pricing across departmen

select category,avg(price) as avg_price from products group by category;

 -- 9. Show number of orders placed per day 
-- Used to track daily business activity and demand trends.

select date(order_date) as order_day,count(*) as oder_placed from orders 
group by date(order_date) order by  order_day;

-- 10. List total payments received per payment method 
-- Helps the finance team understand preferred transaction modes.

select method,sum(amount_paid) as total_payment from payments group by method;

-- 1. Retrieve order details along with the customer name (INNER JOIN) 
-- Used for displaying which customer placed each order. 

select o.order_id,c.name as customer_name,o.order_date,o.total_amount from orders o 
inner join customers c on o.customer_id = c. customer_id;

-- 2. Get list of products that have been sold (INNER JOIN with order_items) 
-- Used to find which products were actually included in orders. 

select distinct p.product_id,p.name,p.category 
from products p inner join order_items oi on p.product_id = oi. product_id;

-- 3. List all orders with their payment method (INNER JOIN) 

select o.order_id,p.method,o.total_amount 
from orders o inner join payments p on o.order_id = p.order_id;

-- 4. Get list of customers and their orders (LEFT JOIN) 
-- Used to find all customers and see who has or hasn’t placed orders. 

select c.customer_id,c.name,o.order_id,o.order_date 
from customers c left join orders o on c.customer_id = o.customer_id;

-- 5. List all products along with order item quantity (LEFT JOIN) 
-- Useful for inventory teams to track what sold and what hasn’t.

select p.product_id,p.name,oi.quantity from 
products p left join order_items oi on p.product_id = oi.product_id;
 
-- 6. List all payments including those with no matching orders (RIGHT JOIN) 
-- Rare but used when ensuring all payments are mapped correctly.

 select  p.payment_id,p.amount_paid,o.order_id from
 payments p right join orders o on p.order_id = o.order_id;
 
-- 7. Combine data from three tables: customer, order, and payment 
-- Used for detailed transaction reports.

SELECT c.name, o.order_id, o.total_amount, p.method, p.payment_date
FROM customers c JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id;

-- 1. List all products priced above the average product price 
-- Used by pricing analysts to identify premium-priced products. 

SELECT product_id, name, price FROM products  WHERE price > (
SELECT AVG(price) FROM products);

-- 2. Find customers who have placed at least one order 
-- Used to identify active customers for loyalty campaigns. 

SELECT customer_id, name FROM customers
WHERE customer_id IN (
SELECT DISTINCT customer_id FROM orders);

-- 3. Show orders whose total amount is above the average for that customer 
-- Used to detect unusually high purchases per customer.

select * from orders o where total_amount > (
select avg( total_amount) from  orders where  customer_id = o.customer_id);

-- 4. Display customers who haven’t placed any orders 
-- Used for re-engagement campaigns targeting inactive users. 

SELECT customer_id FROM customers
WHERE customer_id NOT IN (SELECT customer_id FROM orders);

-- 5. Show products that were never ordered 
-- Helps with inventory clearance decisions or product deactivation.

SELECT product_id, name FROM products
WHERE product_id NOT IN (SELECT product_id FROM order_items);


-- 6. Show highest value order per customer 
-- Used to identify the largest transaction made by each customer. 

SELECT order_id, customer_id, total_amount FROM orders o
WHERE total_amount = (SELECT MAX(total_amount) FROM orders
WHERE customer_id = o.customer_id);

-- 7. Highest Order Per Customer (Including Names) 
-- Used to identify the largest transaction made by each customer. Outputs name as well. 

SELECT o.order_id, o.customer_id, c.name AS customer_name, o.total_amount
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
WHERE o.total_amount = (SELECT MAX(total_amount)FROM orders
WHERE customer_id = o.customer_id);

-- 1. List all customers who have either placed an order or written a product review 
-- Used to identify engaged customers from different activity areas. 

select name from customers where customer_id in
(select distinct customer_id from orders union 
select distinct customer_id from product_reviews);

-- 2. List all customers who have placed an order as well as reviewed a product [intersect not supported] 
-- Used to identify highly engaged customers for rewards.

select distinct customer_id from orders where customer_id in 
(SELECT customer_id FROM product_reviews);


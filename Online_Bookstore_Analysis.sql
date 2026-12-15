-- ============================================================================
-- Project  : Online Bookstore Sales Analysis
-- Author   : Jeet Sarkar
-- Database : MySQL 8.0+
-- Purpose  : Load bookstore data (books, customers, orders) and answer
--            20 business questions on inventory, sales and customers.
-- Run      : From the project root folder:
--              mysql --local-infile=1 -u root -p -e "source sql/bookstore_analysis.sql"
--            In MySQL Workbench, replace 'data/...' with full file paths.
-- Warning  : Section 1 drops and recreates the `bookstore` database.
-- ============================================================================

-- ============================================================================
-- 1. DATABASE AND TABLE SETUP (DDL)
-- ============================================================================

CREATE DATABASE bookstore;
USE bookstore;
CREATE TABLE books (
	book_id INT PRIMARY KEY,
	title VARCHAR(100),
	author VARCHAR(100),
	genre VARCHAR(100),
	published_year INT,
	price NUMERIC(10,2),
	stock SMALLINT
);
CREATE TABLE customers(
	customer_id INT PRIMARY KEY,
	name VARCHAR(100),
	email VARCHAR(100),
	phone INT,            -- an identifier, never used in arithmetic
	city VARCHAR(50),
	country VARCHAR(100)
);
CREATE TABLE orders(
	order_id INT PRIMARY KEY,
	customer_id INT,
	book_id INT,
	order_date DATE,
	quantity SMALLINT,
	total_amount NUMERIC(10,2),
	FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    FOREIGN KEY (book_id) REFERENCES books (book_id)
);

-- ============================================================================
-- 2. DATA LOADING
-- Parent tables (books, customers) are loaded before orders.
-- ============================================================================
-- Needs admin rights; enables loading files from the client machine.
SET GLOBAL local_infile = 1;  

LOAD DATA LOCAL INFILE 'data/Books.csv'
INTO TABLE books 
CHARACTER SET latin1
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/Customers.csv'
INTO TABLE customers
CHARACTER SET latin1
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/Orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
	(order_id, customer_id, book_id, @order_date, quantity, total_amount)
SET
	order_date = STR_TO_DATE(@order_date, '%d-%m-%Y');  -- source is DD-MM-YYYY

-- Sanity check: each table should hold 500 rows.
SELECT 'books' AS table_name, COUNT(*) AS row_count FROM books
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;

-- ============================================================================
-- 3. BASIC ANALYSIS
-- ============================================================================

-- Q1. Which books are in the Fiction genre?
SELECT title, genre FROM books
WHERE genre='Fiction';

-- Q2. Which books were published after 1950?
SELECT title, published_year FROM books;

-- Q3. Which customers are from Canada?
SELECT customer_id, name, country FROM customers
WHERE country='Canada';

-- Q4. Which orders were placed in November 2023?
SELECT order_id, customer_id, book_id, order_date FROM orders
WHERE order_date LIKE '2023-11-%';

-- Q5. How many books are in stock in total?
SELECT SUM(stock) AS total_stock
FROM books;

-- Q6. What is the most expensive book?
SELECT * FROM books
ORDER BY price DESC
LIMIT 1;

-- Q7. Which customers ordered more than one copy in a single order?
SELECT * FROM orders
WHERE quantity>1;

-- Q8. Which orders exceed $20?
SELECT * FROM orders
WHERE total_amount>20;

-- Q9. Which genres does the store carry?
SELECT DISTINCT genre FROM books;

-- Q10. Which book(s) have the lowest stock?
SELECT * FROM books
WHERE stock<10;

-- Q11. What is the total revenue from all orders?
SELECT SUM(total_amount) AS total_revenue 
FROM orders;

-- ============================================================================
-- 4. ADVANCED ANALYSIS
-- ============================================================================

-- Q1. How many books were sold in each genre?
SELECT b.genre, SUM(quantity) AS total_no_book
FROM orders o
RIGHT JOIN books b
ON b.book_id=o.book_id
GROUP BY b.genre
;

-- Q2. What is the average price of a Fantasy book?
SELECT AVG(price) AS avg_price_fantasy
FROM books
WHERE genre='Fantasy';
SELECT * FROM orders;

-- Q3. Which customers placed at least two orders?
SELECT c.name, COUNT(o.order_id) AS order_count
FROM customers c
RIGHT JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.name
HAVING order_count>=2;

-- Q4. Which book(s) were ordered most often?
SELECT b.title, b.book_id, COUNT(o.book_id) AS no_of_orders
FROM orders o
RIGHT JOIN books b
ON b.book_id=o.book_id
GROUP BY b.title, b.book_id
ORDER BY no_of_orders DESC;

-- Q6. How many books has each author sold?
SELECT title, genre, price 
FROM books
WHERE genre='Fantasy'
ORDER BY price DESC
LIMIT 1;

-- Q6. How many books has each author sold?
SELECT b.author, o.quantity 
FROM books b 
LEFT JOIN orders o
ON b.book_id=o.book_id
GROUP BY b.author, o.quantity
ORDER BY o.quantity DESC;

-- Q7. Which cities have customers who spent more than $30 in total?
SELECT c.city, o.total_amount
FROM customers c
LEFT JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.city, o.total_amount
HAVING total_amount>30
ORDER BY total_amount ASC;

-- Q8. Who is the highest-spending customer?
SELECT c.customer_id, c.name, SUM(o.total_amount) AS money_spent
FROM customers c
LEFT JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY money_spent DESC;

-- Q9. How much stock remains after fulfilling all orders?
SELECT b.book_id, b.title, b.stock,
	   COALESCE (SUM(o.quantity),0) AS quantity_sold,
       b.stock - COALESCE (SUM(o.quantity),0) AS remaining_quantity
FROM books b
LEFT JOIN orders o
ON b.book_id = o.book_id
GROUP BY b.book_id, b.title;
















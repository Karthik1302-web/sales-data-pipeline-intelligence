CREATE DATABASE sales_pipeline;
USE sales_pipeline;

SELECT * FROM sales;

-- NORMALIZING COLUMN HEADER
ALTER TABLE sales
CHANGE `Order ID` order_id VARCHAR(50),
CHANGE `Order Date` order_date VARCHAR(50),
CHANGE `Ship Date` ship_date VARCHAR(50),
CHANGE `Ship Mode` ship_mode VARCHAR(50),
CHANGE `Customer ID` customer_id VARCHAR(50),
Change `Customer Name` customer_name VARCHAR(50),
CHANGE `Segment` segment VARCHAR(50),
CHANGE `Country` country VARCHAR(50),
CHANGE `City` city Varchar(50),
CHANGE `State` state Varchar(50),
CHANGE `Postal Code` postal_code INT,
CHANGE `Region` region VARCHAR(50),
CHANGE `Product ID` product_id VARCHAR(50),
CHANGE `Category` category VARCHAR(50),
CHANGE `Sub-Category` sub_category VARCHAR(50),
CHANGE `Product Name` product_name VARCHAR(250),
CHANGE `Sales` sales DECIMAL(10,2),
CHANGE `Quantity` quantity INT,
CHANGE `Discount` discount DECIMAL(15,2),
CHANGE `Profit` profit DECIMAL(10,2);

SET SQL_SAFE_UPDATES = 0;

-- UPDATING THE DATA TYPE OF DATE COLUMNS
UPDATE sales
SET order_date = STR_TO_DATE(order_date, '%m/%d/%Y')
WHERE order_date LIKE '%/%';

ALTER TABLE sales
MODIFY order_date DATE;

UPDATE sales
SET ship_date = STR_TO_DATE(ship_date, '%m/%d/%Y')
WHERE ship_date LIKE '%/%';

ALTER TABLE sales
MODIFY ship_date DATE;

-- CREATING DIM_CUSTOMER TABLE
CREATE TABLE dim_customer 
AS
with Dedup as(
SELECT 
	DISTINCT customer_id,
    coalesce(customer_name,'UNKNOWN') AS customer_name,
    coalesce(segment,'UNKNOWN') AS segment
FROM sales)
SELECT 
	ROW_NUMBER() OVER(order by customer_id) as Customer_key,
    customer_id,
    customer_name,
    segment
FROM Dedup;

SELECT * FROM dim_customer;

-- CREATING THE DIM_PRODUCT TABLE
CREATE TABLE dim_product 
AS
WITH rem_dup AS
(SELECT 
	DISTINCT (product_id),
    COALESCE(product_name,'UNKNOWN') AS product_name,
    COALESCE(category,'UNKNOWN') AS category,
    COALESCE(sub_category,'UNKNOWN') AS sub_category
FROM sales)
SELECT 
	ROW_NUMBER() OVER(ORDER BY product_id) as product_key,
    product_id,
    product_name,
    category,
    sub_category
FROM rem_dup;
	
SELECT * FROM dim_product;

-- CREATING DIM_REGION TABLE
CREATE TABLE dim_region 
AS
WITH clean_region AS(
SELECT 
	COALESCE(country,'UNKNOWN') AS country,
    COALESCE(city,'UNKNOWN') AS city,
    COALESCE(state,'UNKNOWN') AS state,
    COALESCE(postal_code,'UNKNOWN') AS postal_code,
    COALESCE(region,'UNKNOWN') AS region
FROM sales)
SELECT 
	ROW_NUMBER()OVER( ORDER BY country) AS region_key,
	country,
    city,
    state,
    postal_code,
    region
FROM clean_region;

SELECT * FROM dim_region;

DROP TABLE dim_date;
-- CREATING DIM DATE TABLE 
CREATE TABLE dim_date
AS
SELECT 
	ROW_NUMBER() OVER(ORDER BY order_date) AS date_key,
	order_date
FROM sales;

SELECT * FROM dim_date;

-- CREATE fact_sales TABLE
CREATE TABLE fact_sales (
    order_id VARCHAR(50),
    customer_key INT,
    product_key INT,
    region_key INT,
    date_key INT,
    sales DECIMAL(10,2),
    quantity INT,
    discount DECIMAL(10,2),
    profit DECIMAL(10,2)
);

INSERT INTO fact_sales
SELECT 
    s.order_id,
    c.customer_key,
    p.product_key,
    r.region_key,
    d.date_key,
    s.sales,
    s.quantity,
    s.discount,
    s.profit
FROM sales s
JOIN dim_customer c
    ON s.customer_id = c.customer_id
JOIN dim_product p
    ON s.product_id = p.product_id
JOIN dim_region r
    ON s.country = r.country
   AND s.state = r.state
   AND s.city = r.city
JOIN dim_date d
    ON s.order_date = d.order_date;

ALTER TABLE fact_sales 
ADD COLUMN fact_key INT AUTO_INCREMENT PRIMARY KEY;


SELECT * FROM fact_sales;

-- Business Insights
-- 1.Top Product by Revenue
SELECT 
	p.product_id,
	p.product_name,
    SUM(s.sales*s.quantity) as total_revenue
FROM dim_product p
LEFT JOIN sales s
ON p.product_id = s.product_id
GROUP BY 
	p.product_id,
    p.product_name
ORDER BY SUM(s.sales*s.quantity) DESC;

-- 2.TOP CUSTOMER BY SALES
SELECT 
	c.customer_id,
    c.customer_name,
    SUM(s.sales*s.quantity) as total_sales
FROM dim_customer c
LEFT JOIN sales s
ON c.customer_id = s.customer_id
GROUP BY 
	c.customer_id,
    s.order_id,
    c.customer_name
ORDER BY SUM(s.sales*s.quantity) DESC;

-- 3.Top region by revenue
SELECT
	r.region,
    r.country,
    r.state,
    SUM(f.sales*f.quantity) as total_sales
FROM dim_region r
LEFT JOIN fact_sales f
ON r.region_key = f.region_key
GROUP BY 
	r.region,
    r.country,
    r.state
ORDER BY SUM(f.sales*f.quantity) DESC;

-- 4.TOP PRODUCT BY QUANTITY SOLD
SELECT 
	p.product_id,
    p.product_name,
    SUM(f.quantity) as total_quantity
FROM dim_product p
LEFT JOIN fact_sales f
ON p.product_key = f.product_key
GROUP BY 
	p.product_id,
    p.product_name
ORDER  BY SUM(f.quantity) DESC;
	
-- 5.TOP PRODUCT THAT GAIN PROFIT
SELECT 
	p.product_id,
    p.product_name,
    SUM(f.profit) as total_profit
FROM dim_product p
LEFT JOIN fact_sales f
ON p.product_key = f.product_key
GROUP BY 
	p.product_id,
    p.product_name
ORDER BY SUM(f.profit) DESC;

-- 6.TOP REGION ACHIEVED PROFIT
SELECT 
	r.region,
    r.country,
    r.state,
    SUM(f.profit) as total_profit
FROM dim_region r
LEFT JOIN fact_sales f
ON r.region_key = f.region_key
GROUP BY 
	r.region,
    r.country,
    r.state
ORDER BY SUM(f.profit) DESC;


    










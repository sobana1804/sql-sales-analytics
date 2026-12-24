-- Sales Analytics (PostgreSQL)

-- 1. Setup (run in psql)
CREATE DATABASE sales_analytics;
\c sales_analytics
CREATE SCHEMA gold;

CREATE TABLE gold.dim_customers (
    customer_key INT, customer_id INT, customer_number VARCHAR(50),
    first_name VARCHAR(50), last_name VARCHAR(50), country VARCHAR(50),
    marital_status VARCHAR(50), gender VARCHAR(50),
    birthdate DATE, create_date DATE
);

CREATE TABLE gold.dim_products (
    product_key INT, product_id INT, product_number VARCHAR(50),
    product_name VARCHAR(50), category_id VARCHAR(50), category VARCHAR(50),
    subcategory VARCHAR(50), maintenance VARCHAR(50), cost INT,
    product_line VARCHAR(50), start_date DATE
);

CREATE TABLE gold.fact_sales (
    order_number VARCHAR(50), product_key INT, customer_key INT,
    order_date DATE, shipping_date DATE, due_date DATE,
    sales_amount INT, quantity INT, price INT
);

-- Change the paths to where your CSV files are
\copy gold.dim_customers FROM 'gold.dim_customers.csv' WITH (FORMAT csv, HEADER true)
\copy gold.dim_products FROM 'gold.dim_products.csv' WITH (FORMAT csv, HEADER true)
\copy gold.fact_sales FROM 'gold.fact_sales.csv' WITH (FORMAT csv, HEADER true)

-- 2. Yearly sales
SELECT EXTRACT(YEAR FROM order_date) AS order_year,
       SUM(sales_amount) AS total_sales,
       COUNT(DISTINCT customer_key) AS total_customers,
       SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY order_year
ORDER BY order_year;

-- 3. Date range check
SELECT MIN(order_date), MAX(order_date) FROM gold.fact_sales;

-- 4. Running total
SELECT order_year, total_sales,
       SUM(total_sales) OVER (ORDER BY order_year) AS running_total
FROM (
    SELECT EXTRACT(YEAR FROM order_date) AS order_year,
           SUM(sales_amount) AS total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY order_year
) AS yearly
ORDER BY order_year;

-- 5. Category performance vs previous year (full years only)
WITH yearly AS (
    SELECT p.category,
           EXTRACT(YEAR FROM f.order_date) AS order_year,
           SUM(f.sales_amount) AS total_sales
    FROM gold.fact_sales f
    JOIN gold.dim_products p ON f.product_key = p.product_key
    WHERE f.order_date >= '2011-01-01' AND f.order_date < '2014-01-01'
    GROUP BY p.category, order_year
)
SELECT category, order_year, total_sales,
       total_sales - LAG(total_sales) OVER (PARTITION BY category ORDER BY order_year) AS change
FROM yearly
ORDER BY category, order_year;

-- 6. Customer report view with segmentation
CREATE VIEW gold.report_customers AS
WITH customer AS (
    SELECT f.customer_key,
           CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
           COUNT(DISTINCT f.order_number) AS total_orders,
           SUM(f.sales_amount) AS spending,
           (EXTRACT(YEAR FROM MAX(f.order_date)) - EXTRACT(YEAR FROM MIN(f.order_date))) * 12
           + EXTRACT(MONTH FROM MAX(f.order_date)) - EXTRACT(MONTH FROM MIN(f.order_date)) AS months
    FROM gold.fact_sales f
    JOIN gold.dim_customers c ON f.customer_key = c.customer_key
    WHERE f.order_date IS NOT NULL
    GROUP BY f.customer_key, c.first_name, c.last_name
)
SELECT *,
       CASE
           WHEN months >= 12 AND spending > 5000 THEN 'VIP'
           WHEN months >= 12 THEN 'Regular'
           ELSE 'New'
       END AS segment
FROM customer;

SELECT segment, COUNT(*) AS total_customers
FROM gold.report_customers
GROUP BY segment
ORDER BY total_customers DESC;

-- 7. Top 5 customers
SELECT * FROM gold.report_customers ORDER BY spending DESC LIMIT 5;

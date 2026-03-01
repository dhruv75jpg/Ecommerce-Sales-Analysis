USE sales;
SHOW TABLES;

-- DUPLICATES

SELECT *
FROM
(SELECT *,
	row_number() OVER( PARTITION BY 
    city,
order_date,
order_id,
order_source,
order_status,
quantity,
sales,
sku)  as rn
  FROM ecommercepk)t
WHERE rn >1;

drop table ecommercepk1;

CREATE TABLE `ecommercepk1` (
  `order_id` int DEFAULT NULL,
  `order_status` text,
  `order_source` text,
  `order_date` text,
  `category` text,
  `sku` text,
  `quantity` int DEFAULT NULL,
  `sales` int DEFAULT NULL,
  `city` text,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO ecommercepk1
SELECT *,
	row_number() OVER( PARTITION BY 
    city,
order_date,
order_id,
order_source,
order_status,
quantity,
sales,
sku)  as row_num
  FROM ecommercepk;

  ALTER TABLE ecommercepk1
  DROP column row_num;
  
	-- daily adspend DEDUPLICATION
   
select * from daily_adspend;

SELECT * 
FROM(
  SELECT *,
	ROW_NUMBER() OVER( PARTITION BY
		`Page Name`,
        Day,
        `Amount spent (PKR)`,
        `Reporting starts`,
        `Reporting ends`) AS rn
        FROM daily_adspend)T
        WHERE rn=1;
        
ALTER TABLE daily_adspend
MODIFY `Reporting starts` DATE;

ALTER TABLE daily_adspend
MODIFY `Reporting ends` DATE;

ALTER TABLE daily_adspend
MODIFY `Day` DATE;
  
-- CHECKING NULLS

SELECT * FROM ecommercepk1
WHERE order_id IS  NULL or order_id = '';

-- 
-- Quick overview of the second table
SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT sku) AS unique_products,
    COUNT(DISTINCT city) AS unique_cities,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales
FROM ecommercepk1;

-- ORDER CHURN CANCEL/COMPLETED

SELECT order_status, COUNT(*) 
FROM ecommercepk1
GROUP BY order_status;

-- order source affects cancellations
SELECT order_status, order_source ,  COUNT(*)
FROM ecommercepk1
GROUP BY order_status, order_source 
-- HAVING order_status = 'Shipped' AND order_status = 'Cancelled' 
order by order_status;

SELECT order_source, 
ROUND(
	SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0/ COUNT(*),2)
    AS 'CANCEL_RATE',
ROUND(
	SUM(CASE WHEN order_status = 'Shipped' THEN 1 ELSE 0 END) * 100.0/ COUNT(*),2)
    AS 'SHIP_RATE'
FROM ecommercepk1
-- WHERE order_status = 'Shipped' Or order_status = 'Cancelled' 
GROUP BY order_source;

-- top-performing and worst-performing categories and cities

SELECT category, city,
ROUND(
	SUM(CASE
		WHEN order_status = 'Shipped' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'SHIP_RATE',
ROUND(
	SUM(CASE
		WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'Cancel_RATE'
FROM ecommercepk1
GROUP BY category, city 
ORDER BY 'SHIP_RATE' OR 'CANCEL_RATE' DESC;

SELECT * FROM ecommercepk1;

-- BUSINESS INTELLIGENCE PROJECT

-- Step 1: Time-Based Trends
-- Task 1.1: Daily SHIP_RATE & CANCEL_RATE

SELECT order_date,
ROUND(
	SUM(CASE
		WHEN order_status = 'Shipped' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'SHIP_RATE',
ROUND(
	SUM(CASE
		WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'Cancel_RATE'
FROM ecommercepk1
GROUP BY order_date; 

-- Task 1.2: Monthly SHIP_RATE & CANCEL_RATE

WITH MONTH_CTE AS
(SELECT*,
MONTH(str_to_date(order_date,'%d/%m/%Y')) AS MONTHLY
FROM ecommercepk1
)
SELECT order_date,
ROUND(
	SUM(CASE
		WHEN order_status = 'Shipped' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'SHIP_RATE',
ROUND(
	SUM(CASE
		WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'Cancel_RATE'
FROM MONTH_CTE
WHERE MONTHLY = '06'
GROUP BY order_date, MONTHLY;

-- Task 1.3: Daily Revenue & Quantity Trends

SELECT order_id, order_date, SUM(quantity), SUM(sales) AS SALES_REVENUE 
FROM ecommercepk1
GROUP BY order_id, order_date
ORDER BY order_id ASC;

-- Task 1.4: Monthly Revenue & Quantity Trends
WITH M_CTE AS(
SELECT *,
MONTH(STR_TO_DATE(order_date, '%d/%m/%Y')) AS MONTHLY
FROM ecommercepk1
)

SELECT order_id, order_date, SUM(quantity), SUM(sales) AS SALES_REVENUE 
FROM M_CTE
WHERE MONTHLY = 03
GROUP BY order_id, order_date
ORDER BY order_id ASC;

-- Task 1.5 (Optional Advanced): Moving Averages / Weekdays

WITH M_CTE AS(
SELECT *, 
MONTH(STR_TO_DATE(order_date, '%d/%m/%Y')) AS MONTHLY
FROM ecommercepk1
)
SELECT MONTHLY, MONTHLY_REVENUE
FROM(
SELECT *,
	sum(sales) OVER(
    PARTITION BY MONTHLY
    ORDER BY MONTHLY ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS MONTHLY_REVENUE
FROM M_CTE) T
WHERE MONTHLY = '1'
GROUP BY MONTHLY, MONTHLY_REVENUE
;

-- Step 2: Source Analysis (Order Source Insights)
-- Step 2.1 – SHIP_RATE & CANCEL_RATE per Source

SELECT order_source, 
ROUND(
	SUM(CASE
		WHEN order_status = 'Shipped' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'SHIP_RATE',
ROUND(
	SUM(CASE
		WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0/COUNT(*),2)
        AS 'Cancel_RATE'
from ecommercepk1
GROUP BY order_source;

-- Step 2.2 – Revenue per Source

SELECT order_source, SUM(sales), SUM(quantity)
FROM ecommercepk1
GROUP BY order_source;

-- Step 2.3 – Average Quantity per Order per Source
SELECT 
    order_id, 
    order_source, 
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales
FROM ecommercepk1
GROUP BY order_id, order_source;

-- TASK 3 Revenue & Quantity Insights
-- TOTAL REVENUE

SELECT category, (SUM(sales)/count(category))*100.0 AS TOTAL_REVENUE
FROM ecommercepk1
GROUP BY category;

-- Task 3.5 – Revenue Concentration (Advanced)

SELECT category, SUM(sales) AS CATEGORY_PCT,
ROUND(
		SUM(sales)* 100.0/(SELECT SUM(sales) FROM ecommercepk1),2)
		AS REVENUE_PCT
FROM ecommercepk1
GROUP BY category
 ;
 
 -- 🔹 STEP 4 – High / Low Performers
-- 🔸 Task 4.1 – Top & Bottom Categories by Revenue

SELECT category, SUM(sales) AS REVENUE
FROM ecommercepk1
GROUP BY category
ORDER BY REVENUE DESC
LIMIT 3;

-- 🔸 Task 4.2 – Top & Bottom Cities by Revenue

SELECT city, SUM(sales) AS REVENUE
FROM ecommercepk1
GROUP BY city
ORDER BY REVENUE DESC
LIMIT 3;

-- 🔸 Task 4.3 – High / Low Cancellation Rate by Category

SELECT category,
ROUND(
	SUM(
    CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) *100.0/COUNT(*),2
    ) AS CANCELLATION_RATE,
ROUND(
	SUM(
    CASE WHEN order_status = 'Shipped' THEN 1 ELSE 0 END) *100.0/COUNT(*),2
    ) AS SHIP_RATE
FROM ecommercepk1
GROUP BY category
ORDER BY CANCELLATION_RATE DESC;

-- 🔸 Task 4.4 – High / Low Revenue per Order (AOV) by Source

SELECT order_source, AVG(order_total)
FROM
(
SELECT order_id, order_source, SUM(sales) AS order_total
FROM ecommercepk1
GROUP BY order_id, order_source)t
GROUP BY order_source;

-- 🔹 STEP 5 – Interaction & Advanced Insights
-- 🔸 Task 5.1 – Source × Category Performance
SELECT category,order_source, SUM(sales) AS TOTAL_REVENUE,
ROUND(
	SUM(sales)*100.0/(SELECT SUM(sales) FROM ecommercepk1),2)
FROM ecommercepk1
GROUP BY category, order_source;

-- CANCELLATION RATE
SELECT category, order_source, 
ROUND(
	SUM( CASE
			WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
            *100.0/ COUNT(*) , 2) AS CANCEL_RATE
FROM ecommercepk1
GROUP BY category, order_source;

-- 🔸 Task 5.2 – City × Category Revenue Matrix

SELECT a.city, b.category, b.category_revenue/a.city_revenue *100.0
FROM 
(SELECT city, SUM(sales) city_revenue
FROM ecommercepk1
GROUP BY city
) a
JOIN
(SELECT category, city, SUM(sales) category_revenue
FROM ecommercepk1
GROUP BY category, city
)b
ON a.city = b.city;

-- 🔹 Step 5.3 – High Revenue + High Cancellation (Red Flag Analysis)
SELECT city ,category, SUM(sales) AS REVENUE,
ROUND(
	SUM(CASE
		WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        *100.0/COUNT(*),2) AS CANCEL
FROM ecommercepk1
GROUP BY city, category;

-- 🔹 Step 5.4 – Monthly Trend Analysis

WITH M_CTE AS(
SELECT *, 
MONTH(STR_TO_DATE(order_date, '%d/%m/%Y')) AS MONTHLY
FROM ecommercepk1
)
SELECT MONTHLY, SUM(sales),
ROUND(
	SUM(CASE
		WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        *100.0/COUNT(*),2) AS CANCEL_RATE
FROM M_CTE
GROUP BY MONTHLY
ORDER BY MONTHLY ASC;

-- Find which categories contribute to 80% of total revenue.
/*Aggregate revenue by category

Calculate total revenue using window function

Calculate cumulative revenue (ordered DESC)

Compute revenue %

Compute cumulative % */
SELECT *,
ROUND((REVENUE/TOTAL_REV)*100.0,2) AS REV_PCT,
ROUND((CUMULATIVE_REV/TOTAL_REV)*100.0,2) AS CUM_PCT
FROM(
SELECT category, REVENUE,
	SUM(REVENUE) OVER(
    ORDER BY REVENUE DESC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS CUMULATIVE_REV, SUM(REVENUE) OVER() AS TOTAL_REV
FROM
(
SELECT category, 
	SUM(sales) AS REVENUE
FROM ecommercepk1
GROUP BY category)T)B;

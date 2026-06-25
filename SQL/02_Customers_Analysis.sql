-- Customer Report

-- Purpose:
-- - This report consolidates key customer metrics and behaviors

-- Highlights:
-- 2. Segments customers into categories (VIP, Regular, New) and age groups.
-- 3. Aggregates customer-level metrics:
-- - total orders
-- - total sales
-- - total quantity purchased
-- - total products
-- - lifespan (in months)
-- 4. Calculates valuable KPIs:
-- - recency (months since last order)
-- - average order value
-- - average monthly spend

-- 1. BASE query : Retrieves core columns from table

WITH base_query AS
	(
	SELECT
	f.order_number,
	f.product_key,
	f.order_date,
	f.sales_amount,
	f.quantity,
	c.customer_key,
	c.customer_number,
	concat(c.first_name, ' ', c.last_name) AS Customer_name,
	TIMESTAMPDIFF(YEAR, birthdate, CURDATE()) AS AGE
	FROM fact_sales f
	LEFT JOIN dim_customers c
	ON f.customer_key = c.customer_key
	WHERE order_date IS NOT NULL
	) ,
    
 customer_aggregation AS
 
 -- 2) Customer Aggregations: Summarizes key metrics at the customer level
 
	 (
	SELECT 
	Customer_key,
	Customer_number,
	Customer_name, 
	AGE,
	COUNT(DISTINCT order_number) AS Total_Orders,
	SUM(sales_amount) AS Total_sales,
	SUM(quantity) AS Total_quantity,
	COUNT(DISTINCT product_key) AS Total_Products,
	MAX(order_date) AS Last_order_date,
	TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS Lifespan
	FROM base_query
	GROUP BY
	Customer_key,
	Customer_number,
	Customer_name, 
	AGE
	)

SELECT
Customer_key,
Customer_number,
Customer_name, 
Age,
CASE 
	WHEN age < 20 THEN 'Under 20'
    WHEN age between 20 AND 29 THEN '20-29'
    WHEN age between 30 AND 39 THEN '30-39'
    WHEN age between 40 AND 49 THEN '40-49'
    WHEN age between 50 AND 59 THEN '50-59'
    ELSE '60 & Above'
END AS Age_Group,

CASE 
	WHEN lifespan >= 12 AND Total_sales > 5000  THEN 'VIP CUSTOMER'
	WHEN lifespan >= 12 AND Total_sales <= 5000  THEN 'REGULAR CUSTOMER'
	ELSE 'NEW CUSTOMER'
END AS CUSTOMER_STATUS,

Last_order_date,
TIMESTAMPDIFF(MONTH, Last_order_date, CURDATE()) AS Recency,
Total_Orders,
Total_sales,
Total_quantity,
Total_Products,
Lifespan,

-- Generate average order value 
CASE 
	WHEN total_sales = 0 THEN 0
	ELSE ROUND(total_sales / NULLIF(Total_Orders, 0), 2)
END AS avg_order_value,

-- - average monthly spend

CASE 
	WHEN lifespan = 0 THEN total_sales
	ELSE round(total_sales / lifespan , 0)
END AS avg_monthly_spend

FROM customer_aggregation
;
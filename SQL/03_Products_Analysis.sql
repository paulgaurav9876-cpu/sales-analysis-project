/*

Product Report

Purpose:
- This report consolidates key product metrics and behaviors.

Highlights:
1. Gathers essential fields such as product name, category, subcategory, and cost.
2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
3. Aggregates product-level metrics:
- total orders
- total sales
- total quantity sold
- total customers (unique)
- lifespan (in months)
4. Calculates valuable KPIs:
- recency (months since last sale)
- average order revenue (AOR)
- average monthly revenue
*/


-- product details

WITH product_details AS
	(
	SELECT
    f.customer_key,
	p.product_key,
	p.product_name,
	p.category,
	p.subcategory,
	p.cost,
    f.order_number,
	f.order_date,
	f.sales_amount,
	f.quantity
	FROM dim_products p
	LEFT JOIN fact_sales f
	ON p.product_key = f.product_key
	WHERE order_date IS NOT NULL
	)
,
product_segment AS
	(
	SELECT
	product_key,
	product_name,
	category,
	subcategory,
	MAX(cost) AS cost,
	SUM(sales_amount) AS total_sales,
	SUM(quantity) AS total_quantity,
	COUNT( DISTINCT customer_key) AS Total_customers,
	COUNT(DISTINCT order_number) AS total_orders,
    MIN(order_date) AS First_Order_Date,
	MAX(order_date) AS Last_Order_Date,
	TIMESTAMPDIFF(month, min(order_date), max(order_date)) AS Lifespan
	FROM product_details
	GROUP BY  
	product_key,
	product_name,
	category,
	subcategory
	)
    
SELECT
product_key,
product_name,
category,
subcategory,
cost,
total_sales,

-- PRODUCT SEGMENT
CASE 
	WHEN total_sales < 30000 THEN 'Low-Performers'
    WHEN total_sales BETWEEN 30000 AND 60000 THEN 'Mid-Range'
	ELSE 'High-Performers'
END AS Product_Revenue_Segment,

total_quantity,
Total_customers,
total_orders,
First_Order_Date,
Last_Order_Date,
Lifespan,
TIMESTAMPDIFF(MONTH, Last_Order_Date, CURDATE()) AS recency,

-- - average order revenue (AOR)

 ROUND(total_sales / NULLIF(total_orders, 0), 2) AS average_order_revenue ,

-- - average monthly revenue

CASE
	WHEN lifespan = 0 then total_sales
    ELSE ROUND(total_sales / lifespan, 2)
END AS Avg_monthly_revenue,

-- Average Selling Price

ROUND(total_sales / NULLIF(total_quantity, 0), 2) AS average_selling_price,

-- Average quantity per order

 ROUND(total_quantity /NULLIF(total_orders, 0), 2) AS average_quantity_per_order


FROM product_segment
;
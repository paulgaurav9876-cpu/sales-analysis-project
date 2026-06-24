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
	select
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
	from dim_products p
	left join fact_sales f
	on p.product_key = f.product_key
	where order_date is not null
	)
,
product_segment AS
	(
	select
	product_key,
	product_name,
	category,
	subcategory,
	Max(cost) AS cost,
	sum(sales_amount) AS total_sales,
	sum(quantity) AS total_quantity,
	count( distinct customer_key) AS Total_customers,
	count(distinct order_number) AS total_orders,
    min(order_date) AS First_Order_Date,
	MAX(order_date) AS Last_Order_Date,
	timestampdiff(month, min(order_date), max(order_date)) AS Lifespan
	from product_details
	group by 
	product_key,
	product_name,
	category,
	subcategory
	)
    
select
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
timestampdiff(month, Last_Order_Date, curdate()) As Recency,

-- - average order revenue (AOR)
CASE 
	WHEN total_orders = 0 then  0
    ELSE round(total_sales / total_orders, 0)
END AS  Avg_order_revenue,

-- - average monthly revenue

CASE
	WHEN lifespan = 0 then total_sales
    ELSE round(total_sales / lifespan, 0)
END AS Avg_monthly_revenue,

-- Average quantity per order

CASE
	WHEN total_quantity = 0 then 0
	ELSE round(total_quantity / total_orders, 0)
END AS Avg_quantity_per_order

from product_segment
;
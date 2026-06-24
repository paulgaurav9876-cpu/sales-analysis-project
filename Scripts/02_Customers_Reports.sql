-- Customer Report

-- Purpose:
-- - This report consolidates key customer metrics and behaviors

-- Highlights:
-- 1. Gathers essential fields such as names, ages, and transaction details.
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

-- CREATE VIEW EDA_PROJECT aseda_project
with base_query AS
	(
	select
	f.order_number,
	f.product_key,
	f.order_date,
	f.sales_amount,
	f.quantity,
	c.customer_key,
	c.customer_number,
	concat(c.first_name, ' ', c.last_name) AS Customer_name,
	timestampdiff(year, birthdate, curdate()) AS AGE
	from fact_sales f
	left join dim_customers c
	on f.customer_key = c.customer_key
	where order_date is not null
	) ,
    
 customer_aggregation AS
 
 -- 2) Customer Aggregations: Summarizes key metrics at the customer level
 
	 (
	select 
	Customer_key,
	Customer_number,
	Customer_name, 
	AGE,
	count(distinct order_number) AS Total_Orders,
	sum(sales_amount) AS Total_sales,
	sum(quantity) AS Total_qunatity,
	count(distinct product_key) AS Total_Products,
	max(order_date) AS Last_order_date,
	timestampdiff(month, min(order_date), max(order_date)) AS Lifespan
	from base_query
	group by 
	Customer_key,
	Customer_number,
	Customer_name, 
	AGE
	)

select
Customer_key,
Customer_number,
Customer_name, 
Age,
CASE 
	when age < 20 then 'Under 20'
    when age between 20 and 29 then '20-29'
    when age between 30 and 39 then '30-39'
    when age between 40 and 49 then '40-49'
    when age between 50 and 59 then '50-59'
    ELSE '60 & Above'
END AS 'Age_Group',

CASE 
	WHEN lifespan >= 12 AND Total_sales > 5000  THEN 'VIP CUSTOMER'
	WHEN lifespan >= 12 AND Total_sales <= 5000  THEN 'REGULAR CUSTOMER'
	ELSE 'NEW CUSTOMER'
END AS CUSTOMER_STATUS,

Last_order_date,
timestampdiff(MONTH, Last_order_date, CURDATE()) AS Recency,
Total_Orders,
Total_sales,
Total_qunatity,
Total_Products,
Lifespan,
-- computer average order value 
case 
	when total_sales = 0 then 0
	else round(total_sales / Total_Orders, 0)
end AS avg_order_value,

-- - average monthly spend

case 
	when lifespan = 0 then total_sales
	else round(total_sales / lifespan , 0)
END AS avg_monthly_spend

from customer_aggregation
;

SELECT *
FROM eda_project;

SELECT
CUSTOMER_STATUS,
count(customer_number) as Total_customers,
sum(total_sales) as Total_sales
from eda_project
group by CUSTOMER_STATUS;
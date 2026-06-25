use sales_project;

select *
from fact_sales;
select *
from dim_products;
select * from dim_customers;
SHOW WARNINGS;
DESCRIBE dim_customers;

SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;

show create table dim_customers;
select * from dim_customers;

drop table fact_sales;
drop table dim_products;

CREATE TABLE fact_sales (
    order_number VARCHAR(20),
    product_key INT,
    customer_key INT,
    order_date DATE,
    shipping_date DATE,
    due_date DATE,
    sales_amount DECIMAL(10,2),
    quantity INT,
    price DECIMAL(10,2),

    FOREIGN KEY (customer_key)
        REFERENCES dim_customers(customer_key),

    FOREIGN KEY (product_key)
        REFERENCES dim_products(product_key)
);


LOAD DATA LOCAL INFILE "C:/Users/paulg/OneDrive/Desktop/sales-analysis-project/Datasets/fact_sales.csv"
INTO TABLE fact_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

describe dim_customers;





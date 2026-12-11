CREATE DATABASE ecommerce_project;
USE ecommerce_project;

LOAD DATA LOCAL INFILE 'C:/Users/saloni/Downloads/ecommerce_sales.csv'
INTO TABLE raw_sales
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

use ecommerce_project;
Drop Table if exists raw_sales;
CREATE TABLE raw_sales (
    row_id VARCHAR(255),
    order_id VARCHAR(255),
    order_date VARCHAR(255),
    ship_date VARCHAR(255),
    ship_mode VARCHAR(255),
    customer_id VARCHAR(255),
    customer_name VARCHAR(255),
    segment VARCHAR(255),
    country VARCHAR(255),
    city VARCHAR(255),
    state VARCHAR(255),
    postal_code VARCHAR(255),
    region VARCHAR(255),
    product_id VARCHAR(255),
    category VARCHAR(255),
    sub_category VARCHAR(255),
    product_name VARCHAR(255),
    sales VARCHAR(255),
    quantity VARCHAR(255),
    discount VARCHAR(255),
    profit VARCHAR(255)
);
set global local_infile=1;
LOAD DATA LOCAL INFILE 'C:/sales.csv'
INTO TABLE raw_sales
character set latin1
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
select* from raw_sales;

-- data cleaning
create table sales_staging like raw_sales;
insert into sales_staging
select*from raw_sales;
select*from sales_staging limit 10;

-- remove duplicates
with duplicate_cte as(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY order_id, order_date, ship_date, ship_mode, 
                            customer_id, customer_name, segment, country, 
                            city, state, postal_code, region, product_id, 
                            sales, quantity, discount, profit
               ORDER BY row_id
           ) AS row_num
    FROM sales_staging
)
SELECT * 
FROM duplicate_cte 
WHERE row_num > 1;

select* from sales_staging
where row_id in(3406,3407);
Set SQL_SAFE_UPDATES=0;
delete from sales_staging
where row_id=3407;

-- trim data
select* from sales_staging;
update sales_staging
set
order_id= trim(order_id),
order_date=trim(order_date),
ship_date =trim(ship_date),
customer_id = trim(customer_id),
customer_name =trim(customer_name),
segment= trim(segment),
country= trim(country),
city = trim(city),
state = trim(state),
postal_code = trim(postal_code),
region = trim(region),
product_id= trim(Product_id);

-- data types
describe sales_staging;
select order_date,ship_date
from sales_staging
limit 10;

select order_date,
str_to_date(order_date,'%m/%d/%Y') as converted_date,
ship_date,
str_to_date(ship_date,'%m/%d/%Y') as converted_ship_date
from sales_staging
limit 10;

update sales_staging
set
order_date= str_to_date(order_date,'%m/%d/%Y'),
ship_date=str_to_date(ship_date,'%m/%d/%Y');

alter table sales_staging
modify column order_date date,
modify column ship_date date;
select* from sales_staging;

select*from sales_staging
where order_id is null or order_id=''
or customer_id is null or customer_id=''
or postal_code is null or postal_code=''
or product_id is null or product_id=''
or sales is null;

select*from sales_staging;
select count(distinct order_id) as total_orders,
round(sum(quantity),2) as total_unit_sold,
round(sum(profit),2) as total_profit,
round(sum(sales),2) as totalsales,
round((sum(profit)/sum(sales))*100,2)as profit_margin_pct
from sales_staging;

select sub_category,
round(sum(sales),2 ) as total_sales,
round(sum(profit) ,2)  as total_profit
from sales_staging
group by sub_category
order by total_sales desc;

select category,
round(sum(sales) ,2)  as total_sales,
round(sum(profit),2) as total_profit
from sales_staging
group by category
order by total_sales desc;

select segment,
round(sum(profit),2) as total_profit
from sales_staging
group by segment
order by total_profit desc;

select region,round(sum(sales),2) as total_sales,round(sum(profit),2) as total_profit
from sales_staging
group by region;

with region_total_percent as(
select
sum(case when region= 'West' then sales else 0 end) as west_sales,
sum(case when region= 'East' then sales else 0 end) as east_sales
from sales_staging
)
select 
round((west_sales),2) as west_sales,
round((east_sales),2 )as east_sales,
round((west_sales-east_sales)/east_sales*100,2) percent_more_west
from region_total_percent;

with compare_category as(
select
sum(case when category="furniture"then sales else 0 end) as furniture_sales,
sum(case when category ="technoloy" then sales else 0 end) as technology_sales
from sales_staging
)
select
round((furniture_sales),2) as furniture_sales,
round((technology_sales),2) as technology_sales,
round((furniture_sales- technology_sales)/technology_sales*100,2) as percentage 
from compare_category;

select category,product_id,round(sum(sales),2)as total_sales
from sales_staging
where category= "office supplies"
group by category,product_id
order by total_sales desc
limit 3;

select state,sum(quantity) as total_quantity_ordered from sales_staging
group by state;

select * from sales_staging;
select category,sub_category,product_name, round(max(profit),0) as max_profit from sales_staging
group by category,sub_category,product_name
order by max_profit desc
limit 1;

select* from sales_staging
where category="office supplies"
order by profit desc
limit 1;

select * from sales_staging;














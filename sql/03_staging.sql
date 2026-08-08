-- view customers
create or replace view stg_customers as 
(select customer_id,
        city,
        region,
        gender,
        birth_year,
        extract(year from now()) - birth_year as age,
        signup_date
from dim_customers);

--view product
create or replace view stg_products as 
(select product_id,
        product_name,
        category,
        subcategory,
        list_price,
        cost_price,
        seller_id
from dim_products);

--view seller
create or replace view stg_sellers as 
(select seller_id,
        seller_name,
        seller_region,
        join_date,
        rating
from dim_sellers);

--view orders
create or replace view stg_orders as 
(with base as (select order_id, 
	   order_datetime, 
	   customer_id,
	   product_id,
	   seller_id,
	   quantity,
	   unit_price,
	   discount_pct,
	   channel,
	   payment_method,
	   coalesce(delivery_city,'Unknown') as delivery_city,
	   coalesce(region,'Unknown') as region,
	   order_status,
	   (quantity > 0 and unit_price <= 100000 and unit_price > 0) as is_valid,
	   row_number() over (partition by order_id, product_id order by order_datetime) as rn
from fact_orders)
select order_id, 
	   order_datetime, 
	   customer_id,
	   product_id,
	   seller_id,
	   quantity,
	   unit_price,
	   discount_pct,
	   channel,
	   payment_method,
	   delivery_city,
	   region,
	   order_status,
	   is_valid
from base where rn = 1);
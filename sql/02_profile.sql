--проверяем NULL значения
select count(*) filter (where order_id is null) as miss_order_id,
       count(*) filter (where order_datetime is null) as miss_order_datetime,
       count(*) filter (where customer_id is null) as miss_customer_id,
       count(*) filter (where product_id is null) as miss_product_id,
       count(*) filter (where category is null) as miss_category,
       count(*) filter (where seller_id is null) as miss_seller_id,
       count(*) filter (where quantity is null) as miss_quantity,
       count(*) filter (where unit_price is null) as miss_unit_price,
       count(*) filter (where discount_pct is null) as miss_discount,
       count(*) filter (where channel is null) as miss_channel,
       count(*) filter (where payment_method is null) as miss_payment,
       count(*) filter (where delivery_city is null) as miss_city,
       count(*) filter (where region is null) as miss_region,
       count(*) filter (where order_status is null) as miss_status
from fact_orders;  

--уникальной строкой в таблице fact_orders должна быть пара order_id - product_id, проверяем, что все так и работает
select count(*) 
from (select order_id, product_id from fact_orders
group by 1,2
having count(*) > 1) as dup; 

--смотрим кол-во строк в каждой таблице БД
select count(*) as rows_fact, 
       (select count(*) from dim_customers) as rows_customers,
       (select count(*) from dim_products) as rows_products,
       (select count(*) from dim_sellers) as rows_seller
 from fact_orders; 

--битые числа --
select count(*) filter (where quantity <= 0) as incorrect_qty,
       count(*) filter (where unit_price <= 0 or unit_price > 100000) as incorrect_price,
       count(*) filter (where discount_pct < 0 or discount_pct > 1) as incorrent_discount
from fact_orders;

--проверяем уникальные категории
select category, count(*) from fact_orders
group by 1
order by 1;

--проверяем унрикальные каналы 
select channel, count(*) from fact_orders
group by 1
order by 1;

--проверяем уникальные способы оплаты
select payment_method, count(*) from fact_orders
group by 1
order by 1;

--проверяем уникальные статусы
select order_status, count(*) from fact_orders
group by 1
order by 1;

--проверяем диапазоны дат
select min(order_datetime) as min_date, 
       max(order_datetime) as max_date 
from fact_orders;

--проверяем пропавшие customer, seller, product
select count(*) filter (where c.customer_id is null) as miss_customer,
       count(*) filter (where p.product_id is null) as miss_product, 
       count(*) filter (where s.seller_id is null) as miss_seller
from fact_orders f
LEFT JOIN dim_customers c on f.customer_id=c.customer_id
LEFT JOIN dim_products p on f.product_id=p.product_id
LEFT JOIN dim_sellers s on f.seller_id=s.seller_id;

-- чек клиентов
select max(birth_year) as max_birth,
       min(birth_year) as min_birth,
       count(*) filter (where gender = 'М') as men,
       count(*) filter (where gender = 'Ж') as women,
       count(*) filter (where extract(year from signup_date) < birth_year) as incorrent_date,
       min(signup_date) as min_signup,
       max(signup_date) as max_signup
 from dim_customers;

--чек пола 
select gender, count(*) from dim_customers
group by 1
order by 1;

-- чек дубликатов customers 
select count(*), count(distinct customer_id) from dim_customers;

--чек. дубликатов product
select count(*), count(distinct product_id) from dim_products;

--чек дубликатов seller
select count(*), count(distinct seller_id) from dim_sellers;

--чек категорий 
select count(*), count(*) filter (where f.category is distinct from d.category) from fact_orders f 
inner join dim_products d on d.product_id = f.product_id;

--чек регионов
select count(*), count(*) filter (where f.region is distinct from d.region) from fact_orders f 
inner join dim_customers d on d.customer_id = f.customer_id;
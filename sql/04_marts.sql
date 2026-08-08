create or replace view mart_orders_enriched as 
(select order_datetime :: date as order_date,
	   extract(year from order_datetime) as order_year,
	   date_trunc('month',order_datetime)::date as order_month,
       order_datetime,
       order_id,
       delivery_city,
       so.region as order_region,
       order_status,
       so.customer_id,
       sc.region as customer_region,
       sc.city as customer_city,
       sc.gender as customer_gender,
       sc.age as customer_age,
       sc.signup_date as signup_date_customer,
       so.seller_id as seller_id,
       ss.seller_name as seller_name,
       ss.seller_region as seller_region,
       ss.join_date as signup_date_seller,
       ss.rating as seller_rating,
       so.channel as channel,
       so.payment_method as payment_method,
       so.product_id,
       sp.product_name,
       sp.subcategory,
       sp.category,
       so.unit_price as sales_price,
       sp.list_price as regular_price,
       so.discount_pct,
       sp.cost_price as price_cost,
       so.quantity as quantity,
       --расчетные метрики
       so.unit_price * so.quantity as revenue_sales_price,
       sp.cost_price * so.quantity as revenue_cost_price,
       (so.unit_price - sp.cost_price) * so.quantity as margin,
       (so.unit_price - sp.cost_price) * so.quantity / nullif(so.unit_price * so.quantity,0) as margin_pct,
       so.quantity * sp.list_price - so.unit_price * so.quantity as discount_amount
from stg_orders so 
left join stg_customers sc on so.customer_id = sc.customer_id 
left join stg_products sp on so.product_id = sp.product_id 
left join stg_sellers ss on so.seller_id = ss.seller_id 
where so.is_valid is true)
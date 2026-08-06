-- ============================================================
--  BI_маркетплейс — загрузка сырых данных в PostgreSQL
--  Запуск (одной командой в Терминале):
--    /Library/PostgreSQL/18/bin/psql -h localhost -p 5432 -U postgres -d postgres \
--      -f "/Users/aleksandrblaginin/Documents/Личное/BI_маркетплейс/sql/01_load_raw.sql"
--  psql спросит пароль пользователя postgres (тот, что задавал при установке).
-- ============================================================

SET client_encoding TO 'UTF8';

DROP TABLE IF EXISTS fact_orders;
DROP TABLE IF EXISTS dim_customers;
DROP TABLE IF EXISTS dim_products;
DROP TABLE IF EXISTS dim_sellers;

CREATE TABLE dim_customers (
  customer_id text,
  signup_date date,
  city        text,
  gender      text,
  birth_year  integer,
  region      text
);

CREATE TABLE dim_products (
  product_id   text,
  product_name text,
  category     text,
  subcategory  text,
  list_price   numeric,
  cost_price   numeric,
  seller_id    text
);

CREATE TABLE dim_sellers (
  seller_id     text,
  seller_name   text,
  seller_region text,
  join_date     date,
  rating        numeric
);

CREATE TABLE fact_orders (
  order_id       text,
  order_datetime timestamp,
  customer_id    text,
  product_id     text,
  category       text,
  seller_id      text,
  quantity       integer,
  unit_price     numeric,
  discount_pct   numeric,
  channel        text,
  payment_method text,
  delivery_city  text,
  region         text,
  order_status   text
);

-- \copy читает файл на стороне клиента (от твоего имени), поэтому проблем с правами нет
\copy dim_customers FROM '/Users/aleksandrblaginin/Documents/Личное/BI_маркетплейс/data/dim_customers.csv' WITH (FORMAT csv, HEADER true)
\copy dim_products  FROM '/Users/aleksandrblaginin/Documents/Личное/BI_маркетплейс/data/dim_products.csv'  WITH (FORMAT csv, HEADER true)
\copy dim_sellers   FROM '/Users/aleksandrblaginin/Documents/Личное/BI_маркетплейс/data/dim_sellers.csv'   WITH (FORMAT csv, HEADER true)
\copy fact_orders   FROM '/Users/aleksandrblaginin/Documents/Личное/BI_маркетплейс/data/fact_orders.csv'   WITH (FORMAT csv, HEADER true)

-- проверка: сколько строк загрузилось
SELECT 'dim_customers' AS table_name, count(*) FROM dim_customers
UNION ALL SELECT 'dim_products',  count(*) FROM dim_products
UNION ALL SELECT 'dim_sellers',   count(*) FROM dim_sellers
UNION ALL SELECT 'fact_orders',   count(*) FROM fact_orders;

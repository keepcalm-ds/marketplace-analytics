# Marketplace Analytics — Sales & Margin

End-to-end analytics project on a synthetic marketplace dataset: from raw CSVs to a cleaned, modeled data layer in PostgreSQL and an interactive Tableau dashboard. Built to demonstrate SQL data modeling, data-quality handling, and business-focused BI.

**Live dashboard:** https://public.tableau.com/app/profile/aleksandr.blaginin/viz/MarketplaceSalesMargin/MarketplaceAnalytics

> Data is synthetic and generated for portfolio purposes; no real customer data is used.

---

## Headline results

| KPI | Value |
|---|---|
| Revenue | ₽2.47B |
| Gross margin | 33.5% |
| Orders | 66,661 |
| Average check | ₽37,078 |
| Cancelled orders | 4.9% |

---

## Tech stack

- **PostgreSQL** — storage and transformations
- **SQL** — views, CTEs, window functions, data-quality checks
- **Tableau Public** — dashboard and visualization
- **Git / GitHub** — version control

## Architecture

A layered pipeline (raw → staging → marts), the same separation used in modern analytics engineering:

```
CSV files ──▶ raw (PostgreSQL tables) ──▶ staging (cleaned views) ──▶ marts (analytics view) ──▶ Tableau
             01_load_raw.sql            03_staging.sql            04_marts.sql
```

- **raw** — four source tables loaded as-is from CSV.
- **staging** (`stg_*`) — one cleaned view per source table: fixed types, handled nulls, deduplicated, quality flag.
- **marts** — `mart_orders_enriched`: a single wide, analysis-ready table joining facts to dimensions and computing business metrics. This is what Tableau reads.

## Data model (star schema)

| Table | Grain | Rows |
|---|---|---|
| `fact_orders` | order line (order_id × product_id) | 111,397 |
| `dim_customers` | customer | 9,000 |
| `dim_products` | product | 367 |
| `dim_sellers` | seller | 25 |

Orders span **2024-07-01 to 2026-06-30** (two full years).

## Dataset description

**`fact_orders`** — one row per order line (an order can contain several products):

| Column | Description |
|---|---|
| `order_id` | Order identifier (repeats across lines of the same order) |
| `order_datetime` | Order timestamp |
| `customer_id` | FK → `dim_customers` |
| `product_id` | FK → `dim_products` |
| `category` | Product category, denormalized (clean value is taken from `dim_products`) |
| `seller_id` | FK → `dim_sellers` |
| `quantity` | Units in the line |
| `unit_price` | Price per unit, **already net of discount** |
| `discount_pct` | Discount share, 0–1 |
| `channel` | Acquisition channel: Organic, Paid Search, Social, Email, Referral |
| `payment_method` | Карта / СБП / Кошелёк / Наложенный платёж |
| `delivery_city` | Delivery city (nullable) |
| `region` | Delivery region (nullable → `'Unknown'`) |
| `order_status` | delivered / returned / cancelled |

**`dim_customers`** — one row per customer:

| Column | Description |
|---|---|
| `customer_id` | Primary key |
| `signup_date` | Registration date |
| `city` | Home city |
| `gender` | М / Ж |
| `birth_year` | Year of birth (1965–2005) |
| `region` | Home region |

**`dim_products`** — one row per product:

| Column | Description |
|---|---|
| `product_id` | Primary key |
| `product_name` | Product name |
| `category` | One of 6 categories (Электроника, Спорт и отдых, Дом и сад, Детские товары, Одежда и обувь, Красота и здоровье) |
| `subcategory` | Subcategory |
| `list_price` | Regular (pre-discount) price |
| `cost_price` | Unit cost — used for margin |
| `seller_id` | FK → `dim_sellers` |

**`dim_sellers`** — one row per seller:

| Column | Description |
|---|---|
| `seller_id` | Primary key |
| `seller_name` | Seller name |
| `seller_region` | Seller's region |
| `join_date` | Date the seller joined |
| `rating` | Seller rating |

## Data-quality decisions

Profiling (`02_profile.sql`) surfaced several issues; each was handled deliberately rather than blindly deleted:

| Issue | Rows | Decision |
|---|---|---|
| Exact duplicate order lines | 60 | Removed (kept one per key via `ROW_NUMBER`) |
| Invalid measures (`quantity ≤ 0`, price ≤ 0 or absurdly high) | 95 | Flagged `is_valid = false`, excluded from the mart (audit trail kept) |
| Missing delivery region / city | 1,113 | Kept the orders (valid revenue), labeled `'Unknown'` |
| Category stored in mixed case | 893 | Sourced category from `dim_products` (single source of truth) instead of the fact table |

Referential integrity, dimension key uniqueness, birth-year ranges, and status values were all clean.

## Metric definitions

- **Revenue** = `quantity × unit_price`. Verified against the data that `unit_price` already reflects the discount (`unit_price ≈ list_price × (1 − discount_pct)` for 99.99% of rows), so the discount is **not** applied twice.
- **Gross profit** = revenue − `quantity × cost_price`.
- **Margin %** = `SUM(gross_profit) / SUM(revenue)` — computed at aggregate level, not as an average of per-row ratios.

## Key insights

1. **Q4 growth is discount-driven.** In November–December each year revenue spikes while margin drops — growth "bought" with promotions (Black Friday / 11.11 / New Year). Confirmed by a matching rise in average discount in those months.
2. **March growth is demand-driven.** Revenue peaks in March **without** a margin drop — full-price, holiday-demand growth (March 8), a healthier kind of growth than the Q4 pattern.
3. **Electronics dominates.** `Электроника` is the single largest category by revenue (~₽1B of ₽2.47B).
4. **Central region leads; ~1% of orders lack a delivery region** — a small but real data-quality gap worth flagging to source systems.

## Repository structure

```
sql/
  01_load_raw.sql    -- create tables, load CSVs
  02_profile.sql     -- data-quality profiling
  03_staging.sql     -- cleaned stg_* views
  04_marts.sql       -- mart_orders_enriched
```

Data files are not committed (see `.gitignore`); the load script and this README are enough to reproduce the pipeline.

## How to reproduce

1. Create a PostgreSQL database and run `sql/01_load_raw.sql` (adjust CSV paths).
2. Run `sql/03_staging.sql` and `sql/04_marts.sql` to build the views.
3. Export `mart_orders_enriched` to CSV and connect it in Tableau Public (Public can't connect to a live database).

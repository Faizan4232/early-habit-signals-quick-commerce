-- Project: Early Habit Signals in Quick-Commerce
-- Purpose: Bulk data ingestion

\timing on

\echo Loading departments...
\copy raw.departments FROM 'data/raw/departments.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\echo Loading aisles...
\copy raw.aisles FROM 'data/raw/aisles.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\echo Loading products...
\copy raw.products FROM 'data/raw/products.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\echo Loading orders...
\copy raw.orders FROM 'data/raw/orders.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\echo Loading historical order products...
\copy raw.order_products__prior FROM 'data/raw/order_products__prior.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\echo Loading training order products...
\copy raw.order_products__train FROM 'data/raw/order_products__train.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\echo Data ingestion completed.



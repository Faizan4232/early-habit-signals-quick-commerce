-- Project: Early Habit Signals in Quick-Commerce
-- Database: quick_commerce
-- Purpose: Create database schemas and tables

-- =============================================
-- 1. CREATE SCHEMAS
-- =============================================

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS mart;

-- =============================================
-- 2. DEPARTMENTS TABLE
-- =============================================

CREATE TABLE IF NOT EXISTS raw.departments (
    department_id SMALLINT PRIMARY KEY,
    department TEXT NOT NULL
);

-- =============================================
-- 3. AISLES TABLE
-- =============================================

CREATE TABLE IF NOT EXISTS raw.aisles (
    aisle_id SMALLINT PRIMARY KEY,
    aisle TEXT NOT NULL
);

-- =============================================
-- 4. PRODUCTS TABLE
-- =============================================

CREATE TABLE IF NOT EXISTS raw.products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    aisle_id SMALLINT NOT NULL,
    department_id SMALLINT NOT NULL,

    FOREIGN KEY (aisle_id)
        REFERENCES raw.aisles(aisle_id),

    FOREIGN KEY (department_id)
        REFERENCES raw.departments(department_id)
);

-- =============================================
-- 5. ORDERS TABLE
-- =============================================

CREATE TABLE IF NOT EXISTS raw.orders (
    order_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    eval_set VARCHAR(10) NOT NULL,
    order_number SMALLINT NOT NULL,
    order_dow SMALLINT NOT NULL,
    order_hour_of_day SMALLINT NOT NULL,
    days_since_prior_order NUMERIC(4,1),

    CHECK (eval_set IN ('prior', 'train', 'test')),
    CHECK (order_number >= 1),
    CHECK (order_dow BETWEEN 0 AND 6),
    CHECK (order_hour_of_day BETWEEN 0 AND 23),
    CHECK (days_since_prior_order BETWEEN 0 AND 30),

    UNIQUE (user_id, order_number)
);

-- =============================================
-- 6. HISTORICAL ORDER PRODUCTS
-- =============================================

CREATE TABLE IF NOT EXISTS raw.order_products__prior (
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    add_to_cart_order SMALLINT NOT NULL,
    reordered SMALLINT NOT NULL,

    PRIMARY KEY (order_id, product_id),

    FOREIGN KEY (order_id)
        REFERENCES raw.orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES raw.products(product_id),

    CHECK (add_to_cart_order >= 1),
    CHECK (reordered IN (0, 1))
);

-- =============================================
-- 7. TRAINING ORDER PRODUCTS
-- =============================================

CREATE TABLE IF NOT EXISTS raw.order_products__train (
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    add_to_cart_order SMALLINT NOT NULL,
    reordered SMALLINT NOT NULL,

    PRIMARY KEY (order_id, product_id),

    FOREIGN KEY (order_id)
        REFERENCES raw.orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES raw.products(product_id),

    CHECK (add_to_cart_order >= 1),
    CHECK (reordered IN (0, 1))
);


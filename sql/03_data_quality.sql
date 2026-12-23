-- Project: Early Habit Signals in Quick-Commerce
-- Database: quick_commerce
-- Purpose: Data quality validation

-- =============================================
-- CHECK 01: RECORD COUNT VALIDATION
-- =============================================

WITH actual_counts AS (

    SELECT
        'departments' AS table_name,
        COUNT(*) AS actual_rows
    FROM raw.departments

    UNION ALL

    SELECT 'aisles', COUNT(*)
    FROM raw.aisles

    UNION ALL

    SELECT 'products', COUNT(*)
    FROM raw.products

    UNION ALL

    SELECT 'orders', COUNT(*)
    FROM raw.orders

    UNION ALL

    SELECT 'order_products__prior', COUNT(*)
    FROM raw.order_products__prior

    UNION ALL

    SELECT 'order_products__train', COUNT(*)
    FROM raw.order_products__train

),

expected_counts AS (

    SELECT *
    FROM (
        VALUES
            ('departments', 21),
            ('aisles', 134),
            ('products', 49688),
            ('orders', 3421083),
            ('order_products__prior', 32434489),
            ('order_products__train', 1384617)
    ) AS t(table_name, expected_rows)

)

SELECT
    a.table_name,
    e.expected_rows,
    a.actual_rows,
    a.actual_rows - e.expected_rows AS difference,

    CASE
        WHEN a.actual_rows = e.expected_rows
        THEN 'PASS'
        ELSE 'FAIL'
    END AS quality_status

FROM actual_counts a

JOIN expected_counts e
    ON a.table_name = e.table_name

ORDER BY a.table_name;


-- =============================================
-- CHECK 02: NULL VALUE ANALYSIS
-- =============================================

-- 2.1: Missing values in orders

SELECT
    COUNT(*) AS total_orders,

    COUNT(*) - COUNT(order_id)
        AS missing_order_id,

    COUNT(*) - COUNT(user_id)
        AS missing_user_id,

    COUNT(*) - COUNT(eval_set)
        AS missing_eval_set,

    COUNT(*) - COUNT(order_number)
        AS missing_order_number,

    COUNT(*) - COUNT(order_dow)
        AS missing_order_dow,

    COUNT(*) - COUNT(order_hour_of_day)
        AS missing_order_hour,

    COUNT(*) - COUNT(days_since_prior_order)
        AS missing_days_since_prior_order

FROM raw.orders;


-- 2.2: Missing values in products

SELECT
    COUNT(*) AS total_products,

    COUNT(*) - COUNT(product_id)
        AS missing_product_id,

    COUNT(*) - COUNT(product_name)
        AS missing_product_name,

    COUNT(*) - COUNT(aisle_id)
        AS missing_aisle_id,

    COUNT(*) - COUNT(department_id)
        AS missing_department_id

FROM raw.products;


-- 2.3: Missing values in departments

SELECT
    COUNT(*) AS total_departments,
    COUNT(*) - COUNT(department_id) AS missing_id,
    COUNT(*) - COUNT(department) AS missing_name
FROM raw.departments;


-- 2.4: Missing values in aisles

SELECT
    COUNT(*) AS total_aisles,
    COUNT(*) - COUNT(aisle_id) AS missing_id,
    COUNT(*) - COUNT(aisle) AS missing_name
FROM raw.aisles;


-- 2.5: Missing values in historical order products

SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(order_id) AS missing_order_id,
    COUNT(*) - COUNT(product_id) AS missing_product_id,
    COUNT(*) - COUNT(add_to_cart_order) AS missing_cart_order,
    COUNT(*) - COUNT(reordered) AS missing_reordered
FROM raw.order_products__prior;


-- 2.6: Missing values in training order products

SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(order_id) AS missing_order_id,
    COUNT(*) - COUNT(product_id) AS missing_product_id,
    COUNT(*) - COUNT(add_to_cart_order) AS missing_cart_order,
    COUNT(*) - COUNT(reordered) AS missing_reordered
FROM raw.order_products__train;


-- 2.7: Missing value percentage

SELECT
    COUNT(*) AS total_orders,

    COUNT(*) - COUNT(days_since_prior_order)
        AS missing_values,

    ROUND(
        100.0 * (COUNT(*) - COUNT(days_since_prior_order))
        / NULLIF(COUNT(*), 0),
        2
    ) AS missing_percentage

FROM raw.orders;


-- 2.8: Validate missing values against business rules

SELECT
    COUNT(*) FILTER (
        WHERE order_number = 1
    ) AS first_orders,

    COUNT(*) FILTER (
        WHERE order_number = 1
        AND days_since_prior_order IS NULL
    ) AS expected_nulls,

    COUNT(*) FILTER (
        WHERE order_number > 1
        AND days_since_prior_order IS NULL
    ) AS unexpected_nulls,

    COUNT(*) FILTER (
        WHERE order_number = 1
        AND days_since_prior_order IS NOT NULL
    ) AS invalid_first_order_gaps

FROM raw.orders;


-- =============================================
-- CHECK 04: DATA RANGE AND VALIDITY ANALYSIS
-- =============================================

-- 4.1: Profile numerical ranges in orders

SELECT
    MIN(order_id) AS min_order_id,
    MAX(order_id) AS max_order_id,
    MIN(user_id) AS min_user_id,
    MAX(user_id) AS max_user_id,
    MIN(order_number) AS min_order_number,
    MAX(order_number) AS max_order_number
FROM raw.orders;


-- 4.2: Profile customer purchasing time ranges

SELECT
    MIN(order_dow) AS min_day,
    MAX(order_dow) AS max_day,
    MIN(order_hour_of_day) AS min_hour,
    MAX(order_hour_of_day) AS max_hour,
    MIN(days_since_prior_order) AS min_order_gap,
    MAX(days_since_prior_order) AS max_order_gap
FROM raw.orders;


-- 4.3: Identify invalid order values

SELECT
    COUNT(*) FILTER (
        WHERE order_id <= 0
    ) AS invalid_order_ids,

    COUNT(*) FILTER (
        WHERE user_id <= 0
    ) AS invalid_user_ids,

    COUNT(*) FILTER (
        WHERE order_number NOT BETWEEN 1 AND 100
    ) AS invalid_order_numbers,

    COUNT(*) FILTER (
        WHERE order_dow NOT BETWEEN 0 AND 6
    ) AS invalid_order_days,

    COUNT(*) FILTER (
        WHERE order_hour_of_day NOT BETWEEN 0 AND 23
    ) AS invalid_order_hours,

    COUNT(*) FILTER (
        WHERE days_since_prior_order NOT BETWEEN 0 AND 30
    ) AS invalid_order_gaps,

    COUNT(*) FILTER (
        WHERE eval_set NOT IN ('prior', 'train', 'test')
    ) AS invalid_eval_sets

FROM raw.orders;


-- 4.4: Validate product information

SELECT
    COUNT(*) FILTER (
        WHERE product_id <= 0
    ) AS invalid_product_ids,

    COUNT(*) FILTER (
        WHERE TRIM(product_name) = ''
    ) AS empty_product_names,

    COUNT(*) FILTER (
        WHERE aisle_id <= 0
    ) AS invalid_aisle_ids,

    COUNT(*) FILTER (
        WHERE department_id <= 0
    ) AS invalid_department_ids

FROM raw.products;


-- 4.5: Validate historical order products

SELECT
    MIN(add_to_cart_order) AS min_cart_position,
    MAX(add_to_cart_order) AS max_cart_position,

    COUNT(*) FILTER (
        WHERE add_to_cart_order <= 0
    ) AS invalid_cart_positions,

    COUNT(*) FILTER (
        WHERE reordered NOT IN (0, 1)
    ) AS invalid_reorder_flags

FROM raw.order_products__prior;


-- 4.6: Validate training order products

SELECT
    MIN(add_to_cart_order) AS min_cart_position,
    MAX(add_to_cart_order) AS max_cart_position,

    COUNT(*) FILTER (
        WHERE add_to_cart_order <= 0
    ) AS invalid_cart_positions,

    COUNT(*) FILTER (
        WHERE reordered NOT IN (0, 1)
    ) AS invalid_reorder_flags

FROM raw.order_products__train;


-- 4.7: Validate department and aisle names

SELECT
    'departments' AS table_name,
    COUNT(*) FILTER (
        WHERE department_id <= 0
        OR TRIM(department) = ''
    ) AS invalid_records
FROM raw.departments

UNION ALL

SELECT
    'aisles',
    COUNT(*) FILTER (
        WHERE aisle_id <= 0
        OR TRIM(aisle) = ''
    )
FROM raw.aisles;


-- 4.8: Analyse dataset partitions

SELECT
    eval_set,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT user_id) AS unique_customers
FROM raw.orders
GROUP BY eval_set
ORDER BY total_orders DESC;


-- 4.9: Analyse capped order gaps

SELECT
    COUNT(days_since_prior_order) AS available_gaps,

    COUNT(*) FILTER (
        WHERE days_since_prior_order = 30
    ) AS capped_gaps,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE days_since_prior_order = 30
        ) / NULLIF(COUNT(days_since_prior_order), 0),
        2
    ) AS capped_gap_percentage

FROM raw.orders;


-- =============================================
-- CHECK 05: REFERENTIAL INTEGRITY
-- =============================================

-- 5.1: Products with missing departments

SELECT
    COUNT(*) AS orphan_departments
FROM raw.products p
LEFT JOIN raw.departments d
    ON p.department_id = d.department_id
WHERE d.department_id IS NULL;


-- 5.2: Products with missing aisles

SELECT
    COUNT(*) AS orphan_aisles
FROM raw.products p
LEFT JOIN raw.aisles a
    ON p.aisle_id = a.aisle_id
WHERE a.aisle_id IS NULL;


-- 5.3: Historical purchases with missing orders

SELECT
    COUNT(*) AS orphan_prior_orders
FROM raw.order_products__prior op
LEFT JOIN raw.orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 5.4: Historical purchases with missing products

SELECT
    COUNT(*) AS orphan_prior_products
FROM raw.order_products__prior op
LEFT JOIN raw.products p
    ON op.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 5.5: Training purchases with missing orders

SELECT
    COUNT(*) AS orphan_train_orders
FROM raw.order_products__train ot
LEFT JOIN raw.orders o
    ON ot.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 5.6: Training purchases with missing products

SELECT
    COUNT(*) AS orphan_train_products
FROM raw.order_products__train ot
LEFT JOIN raw.products p
    ON ot.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 5.7: Historical records assigned to wrong partition

SELECT
    COUNT(*) AS invalid_prior_partition
FROM raw.order_products__prior op
INNER JOIN raw.orders o
    ON op.order_id = o.order_id
WHERE o.eval_set <> 'prior';


-- 5.8: Training records assigned to wrong partition

SELECT
    COUNT(*) AS invalid_train_partition
FROM raw.order_products__train ot
INNER JOIN raw.orders o
    ON ot.order_id = o.order_id
WHERE o.eval_set <> 'train';


-- 5.9: Historical orders without product details

SELECT
    COUNT(*) AS prior_orders_without_products
FROM raw.orders o
WHERE o.eval_set = 'prior'
AND NOT EXISTS (
    SELECT 1
    FROM raw.order_products__prior op
    WHERE op.order_id = o.order_id
);


-- 5.10: Training orders without product details

SELECT
    COUNT(*) AS train_orders_without_products
FROM raw.orders o
WHERE o.eval_set = 'train'
AND NOT EXISTS (
    SELECT 1
    FROM raw.order_products__train ot
    WHERE ot.order_id = o.order_id
);


-- =============================================
-- CHECK 06: CUSTOMER ORDER SEQUENCE VALIDATION
-- =============================================

-- 6.1: Customer population

SELECT
    COUNT(DISTINCT user_id) AS total_customers,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(COUNT(DISTINCT user_id), 0),
        2
    ) AS average_orders_per_customer
FROM raw.orders;


-- 6.2: Customer-level order statistics

WITH customer_orders AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders,
        MIN(order_number) AS first_order,
        MAX(order_number) AS last_order
    FROM raw.orders
    GROUP BY user_id
)
SELECT
    MIN(total_orders) AS minimum_orders,
    MAX(total_orders) AS maximum_orders,
    ROUND(AVG(total_orders), 2) AS average_orders,
    COUNT(*) FILTER (
        WHERE total_orders < 4
    ) AS customers_below_minimum,
    COUNT(*) FILTER (
        WHERE total_orders > 100
    ) AS customers_above_maximum,
    COUNT(*) FILTER (
        WHERE first_order <> 1
    ) AS invalid_first_orders,
    COUNT(*) FILTER (
        WHERE total_orders <> last_order
    ) AS inconsistent_order_counts
FROM customer_orders;


-- 6.3: Validate order sequence using ROW_NUMBER

WITH ranked_orders AS (
    SELECT
        user_id,
        order_id,
        order_number,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY order_number
        ) AS expected_order_number
    FROM raw.orders
)
SELECT
    COUNT(*) AS invalid_order_sequences
FROM ranked_orders
WHERE order_number <> expected_order_number;


-- 6.4: Detect sequence gaps using LAG

WITH previous_orders AS (
    SELECT
        user_id,
        order_id,
        order_number,
        LAG(order_number) OVER (
            PARTITION BY user_id
            ORDER BY order_number
        ) AS previous_order_number
    FROM raw.orders
)
SELECT
    COUNT(*) AS sequence_gaps
FROM previous_orders
WHERE previous_order_number IS NOT NULL
AND order_number - previous_order_number <> 1;


-- 6.5: Validate final order partitions

WITH customer_partitions AS (
    SELECT
        user_id,
        COUNT(*) FILTER (
            WHERE eval_set = 'train'
        ) AS train_orders,
        COUNT(*) FILTER (
            WHERE eval_set = 'test'
        ) AS test_orders
    FROM raw.orders
    GROUP BY user_id
)
SELECT
    COUNT(*) FILTER (
        WHERE train_orders + test_orders <> 1
    ) AS invalid_final_partition_count,
    COUNT(*) FILTER (
        WHERE train_orders > 0
        AND test_orders > 0
    ) AS overlapping_train_test_customers
FROM customer_partitions;


-- 6.6: Validate final order position

WITH customer_history AS (
    SELECT
        user_id,
        order_id,
        order_number,
        eval_set,
        MAX(order_number) OVER (
            PARTITION BY user_id
        ) AS last_order_number
    FROM raw.orders
)
SELECT
    COUNT(*) FILTER (
        WHERE eval_set IN ('train', 'test')
        AND order_number <> last_order_number
    ) AS misplaced_final_orders,

    COUNT(*) FILTER (
        WHERE eval_set = 'prior'
        AND order_number = last_order_number
    ) AS invalid_last_prior_orders
FROM customer_history;


-- 6.7: Validate first three orders

SELECT
    COUNT(*) FILTER (
        WHERE order_number = 1
    ) AS first_orders,

    COUNT(*) FILTER (
        WHERE order_number = 2
    ) AS second_orders,

    COUNT(*) FILTER (
        WHERE order_number = 3
    ) AS third_orders,

    COUNT(*) FILTER (
        WHERE order_number BETWEEN 1 AND 3
        AND eval_set <> 'prior'
    ) AS invalid_early_order_partitions

FROM raw.orders;


-- 6.8: Customer order frequency distribution

WITH customer_orders AS (
    SELECT
        user_id,
        COUNT(*) AS total_orders
    FROM raw.orders
    GROUP BY user_id
),
customer_segments AS (
    SELECT
        user_id,
        CASE
            WHEN total_orders BETWEEN 4 AND 10
                THEN '01. 4-10 orders'
            WHEN total_orders BETWEEN 11 AND 20
                THEN '02. 11-20 orders'
            WHEN total_orders BETWEEN 21 AND 40
                THEN '03. 21-40 orders'
            WHEN total_orders BETWEEN 41 AND 60
                THEN '04. 41-60 orders'
            WHEN total_orders BETWEEN 61 AND 100
                THEN '05. 61-100 orders'
            ELSE '06. Outside expected range'
        END AS order_segment
    FROM customer_orders
)
SELECT
    order_segment,
    COUNT(*) AS total_customers,
    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS customer_percentage
FROM customer_segments
GROUP BY order_segment
ORDER BY order_segment;


-- =============================================
-- CHECK 07: BUSINESS RULE VALIDATION
-- =============================================

-- 7.1: Historical basket consistency

WITH basket_summary AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size,
        MIN(add_to_cart_order) AS first_position,
        MAX(add_to_cart_order) AS last_position
    FROM raw.order_products__prior
    GROUP BY order_id
)
SELECT
    COUNT(*) AS total_baskets,

    COUNT(*) FILTER (
        WHERE first_position <> 1
    ) AS invalid_start_positions,

    COUNT(*) FILTER (
        WHERE last_position <> basket_size
    ) AS inconsistent_basket_sizes

FROM basket_summary;


-- 7.2: Training basket consistency

WITH basket_summary AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size,
        MIN(add_to_cart_order) AS first_position,
        MAX(add_to_cart_order) AS last_position
    FROM raw.order_products__train
    GROUP BY order_id
)
SELECT
    COUNT(*) AS total_baskets,

    COUNT(*) FILTER (
        WHERE first_position <> 1
    ) AS invalid_start_positions,

    COUNT(*) FILTER (
        WHERE last_position <> basket_size
    ) AS inconsistent_basket_sizes

FROM basket_summary;


-- 7.3: Basket size statistics

WITH basket_sizes AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size
    FROM raw.order_products__prior
    GROUP BY order_id
)
SELECT
    COUNT(*) AS total_baskets,
    MIN(basket_size) AS minimum_basket_size,
    MAX(basket_size) AS maximum_basket_size,
    ROUND(AVG(basket_size), 2) AS average_basket_size,
    ROUND(STDDEV_SAMP(basket_size), 2)
        AS basket_size_stddev
FROM basket_sizes;


-- 7.4: Invalid reorder flags in first orders

SELECT
    COUNT(*) AS invalid_first_order_reorders
FROM raw.order_products__prior op
INNER JOIN raw.orders o
    ON op.order_id = o.order_id
WHERE o.order_number = 1
AND op.reordered = 1;


-- 7.5: Validate reorder flags against purchase history

WITH all_purchases AS (
    SELECT
        order_id,
        product_id,
        reordered
    FROM raw.order_products__prior

    UNION ALL

    SELECT
        order_id,
        product_id,
        reordered
    FROM raw.order_products__train
),
purchase_history AS (
    SELECT
        o.user_id,
        o.order_number,
        o.eval_set,
        ap.product_id,
        ap.reordered,

        ROW_NUMBER() OVER (
            PARTITION BY o.user_id, ap.product_id
            ORDER BY o.order_number
        ) AS purchase_sequence

    FROM all_purchases ap
    INNER JOIN raw.orders o
        ON ap.order_id = o.order_id
)
SELECT
    eval_set,

    COUNT(*) AS total_purchase_records,

    COUNT(*) FILTER (
        WHERE purchase_sequence = 1
        AND reordered = 1
    ) AS false_reorder_flags,

    COUNT(*) FILTER (
        WHERE purchase_sequence > 1
        AND reordered = 0
    ) AS missed_reorder_flags

FROM purchase_history
GROUP BY eval_set
ORDER BY eval_set;


-- 7.6: Validate test order product availability

SELECT
    'prior' AS source_table,
    COUNT(*) AS invalid_test_product_records
FROM raw.order_products__prior op
INNER JOIN raw.orders o
    ON op.order_id = o.order_id
WHERE o.eval_set = 'test'

UNION ALL

SELECT
    'train',
    COUNT(*)
FROM raw.order_products__train ot
INNER JOIN raw.orders o
    ON ot.order_id = o.order_id
WHERE o.eval_set = 'test';


-- 7.7: Overall historical reorder rate

SELECT
    COUNT(*) AS total_product_purchases,

    COUNT(*) FILTER (
        WHERE reordered = 1
    ) AS repeated_purchases,

    COUNT(*) FILTER (
        WHERE reordered = 0
    ) AS new_purchases,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE reordered = 1
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS reorder_percentage

FROM raw.order_products__prior;


-- 7.8: Historical basket size distribution

WITH basket_sizes AS (
    SELECT
        order_id,
        COUNT(*) AS basket_size
    FROM raw.order_products__prior
    GROUP BY order_id
),
basket_segments AS (
    SELECT
        order_id,
        CASE
            WHEN basket_size BETWEEN 1 AND 5
                THEN '01. Small (1-5)'
            WHEN basket_size BETWEEN 6 AND 10
                THEN '02. Medium (6-10)'
            WHEN basket_size BETWEEN 11 AND 20
                THEN '03. Large (11-20)'
            WHEN basket_size BETWEEN 21 AND 40
                THEN '04. Very large (21-40)'
            ELSE '05. Bulk (41+)'
        END AS basket_segment
    FROM basket_sizes
)
SELECT
    basket_segment,
    COUNT(*) AS total_orders,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS order_percentage

FROM basket_segments
GROUP BY basket_segment
ORDER BY basket_segment;


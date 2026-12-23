
-- =============================================
-- PROJECT: Early Habit Signals in Quick-Commerce
-- PURPOSE: Automated Data Quality Testing
-- =============================================

WITH validation_results AS (

    -- Test 01: Department count

    SELECT
        1 AS test_id,
        'Department row count' AS test_name,
        21::BIGINT AS expected_value,
        COUNT(*) AS actual_value
    FROM raw.departments

    UNION ALL

    -- Test 02: Aisle count

    SELECT
        2,
        'Aisle row count',
        134,
        COUNT(*)
    FROM raw.aisles

    UNION ALL

    -- Test 03: Product count

    SELECT
        3,
        'Product row count',
        49688,
        COUNT(*)
    FROM raw.products

    UNION ALL

    -- Test 04: Order count

    SELECT
        4,
        'Order row count',
        3421083,
        COUNT(*)
    FROM raw.orders

    UNION ALL

    -- Test 05: Historical purchase count

    SELECT
        5,
        'Historical purchase row count',
        32434489,
        COUNT(*)
    FROM raw.order_products__prior

    UNION ALL

    -- Test 06: Training purchase count

    SELECT
        6,
        'Training purchase row count',
        1384617,
        COUNT(*)
    FROM raw.order_products__train

    UNION ALL

    -- Test 07: Customer count

    SELECT
        7,
        'Unique customer count',
        206209,
        COUNT(DISTINCT user_id)
    FROM raw.orders

    UNION ALL

    -- Test 08: Unexpected NULL values

    SELECT
        8,
        'Unexpected NULL order gaps',
        0,
        COUNT(*)
    FROM raw.orders
    WHERE order_number > 1
    AND days_since_prior_order IS NULL

    UNION ALL

    -- Test 09: First-order gap consistency

    SELECT
        9,
        'Invalid first-order gaps',
        0,
        COUNT(*)
    FROM raw.orders
    WHERE order_number = 1
    AND days_since_prior_order IS NOT NULL

    UNION ALL

    -- Test 10: Invalid order values

    SELECT
        10,
        'Invalid order values',
        0,
        COUNT(*)
    FROM raw.orders
    WHERE order_id <= 0
       OR user_id <= 0
       OR order_number NOT BETWEEN 1 AND 100
       OR order_dow NOT BETWEEN 0 AND 6
       OR order_hour_of_day NOT BETWEEN 0 AND 23
       OR days_since_prior_order NOT BETWEEN 0 AND 30
       OR eval_set NOT IN ('prior', 'train', 'test')

    UNION ALL

    -- Test 11: Invalid product names

    SELECT
        11,
        'Empty product names',
        0,
        COUNT(*)
    FROM raw.products
    WHERE TRIM(product_name) = ''

    UNION ALL

    -- Test 12: Duplicate customer order numbers

    SELECT
        12,
        'Duplicate customer order sequences',
        0,
        COUNT(*)
    FROM (
        SELECT user_id, order_number
        FROM raw.orders
        GROUP BY user_id, order_number
        HAVING COUNT(*) > 1
    ) duplicates

    UNION ALL

    -- Test 13: Missing product departments

    SELECT
        13,
        'Orphan product departments',
        0,
        COUNT(*)
    FROM raw.products p
    WHERE NOT EXISTS (
        SELECT 1
        FROM raw.departments d
        WHERE d.department_id = p.department_id
    )

    UNION ALL

    -- Test 14: Missing product aisles

    SELECT
        14,
        'Orphan product aisles',
        0,
        COUNT(*)
    FROM raw.products p
    WHERE NOT EXISTS (
        SELECT 1
        FROM raw.aisles a
        WHERE a.aisle_id = p.aisle_id
    )

    UNION ALL

    -- Test 15: Invalid historical partitions

    SELECT
        15,
        'Invalid historical purchase partitions',
        0,
        COUNT(*)
    FROM raw.order_products__prior op
    JOIN raw.orders o
        ON op.order_id = o.order_id
    WHERE o.eval_set <> 'prior'

    UNION ALL

    -- Test 16: Invalid training partitions

    SELECT
        16,
        'Invalid training purchase partitions',
        0,
        COUNT(*)
    FROM raw.order_products__train ot
    JOIN raw.orders o
        ON ot.order_id = o.order_id
    WHERE o.eval_set <> 'train'

    UNION ALL

    -- Test 17: Invalid customer histories

    SELECT
        17,
        'Invalid customer order histories',
        0,
        COUNT(*)
    FROM (
        SELECT user_id
        FROM raw.orders
        GROUP BY user_id
        HAVING MIN(order_number) <> 1
            OR MAX(order_number) <> COUNT(*)
            OR COUNT(*) NOT BETWEEN 4 AND 100
    ) invalid_customers

    UNION ALL

    -- Test 18: Invalid final partition count

    SELECT
        18,
        'Invalid final order partition count',
        0,
        COUNT(*)
    FROM (
        SELECT user_id
        FROM raw.orders
        GROUP BY user_id
        HAVING COUNT(*) FILTER (
            WHERE eval_set IN ('train', 'test')
        ) <> 1
    ) invalid_partitions

    UNION ALL

    -- Test 19: Invalid early order partitions

    SELECT
        19,
        'Invalid first three order partitions',
        0,
        COUNT(*)
    FROM raw.orders
    WHERE order_number BETWEEN 1 AND 3
    AND eval_set <> 'prior'

    UNION ALL

    -- Test 20: First-order reorder flags

    SELECT
        20,
        'Invalid first-order reorder flags',
        0,
        COUNT(*)
    FROM raw.order_products__prior op
    JOIN raw.orders o
        ON op.order_id = o.order_id
    WHERE o.order_number = 1
    AND op.reordered = 1

)

SELECT
    test_id,
    test_name,
    expected_value,
    actual_value,
    actual_value - expected_value AS difference,

    CASE
        WHEN actual_value = expected_value
            THEN 'PASS'
        ELSE 'FAIL'
    END AS status

FROM validation_results
ORDER BY test_id;


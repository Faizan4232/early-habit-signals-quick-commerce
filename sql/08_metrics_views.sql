CREATE VIEW v_orders_clean AS
SELECT *
FROM orders
WHERE eval_set = 'prior';
SELECT user_id,
       AVG(days_since_prior_order) AS avg_gap
FROM orders
WHERE order_number <= 3
GROUP BY user_id;
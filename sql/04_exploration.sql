SELECT order_hour_of_day,
       COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour_of_day;
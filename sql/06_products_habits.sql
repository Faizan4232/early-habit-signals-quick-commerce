SELECT product_id,
       AVG(reordered::numeric) AS reorder_rate
FROM order_products_prior
GROUP BY product_id;
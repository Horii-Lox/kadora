SELECT
    c.name,
    SUM(o.amount) AS total_amount,
    COUNT(o.id)   AS order_count
FROM customers AS c
INNER JOIN orders AS o
    ON c.id = o.customer_id
WHERE o.order_date >= '2026-01-01'
GROUP BY c.name
HAVING SUM(o.amount) >= 5000
ORDER BY SUM(o.amount) DESC;
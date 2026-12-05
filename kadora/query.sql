SELECT name AS 商品名, price AS 価格
FROM products
WHERE price >= 300
ORDER BY price DESC
LIMIT 3;
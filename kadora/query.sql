CREATE TABLE products(
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    price INT,
    category VARCHAR(50)
);



INSERT INTO products (id, name, price, category) VALUES
    (1, 'ノート', 150, '文房具'),
    (2, '魔法のペン', 600, '文房具'),
    (3, 'コーヒー', 300, '飲み物');


UPDATE products
SET price = 700
WHERE id = 2;


DELETE FROM products
WHERE id = 3;


SELECT * FROM products;

INSERT INTO products(id,name,price,category)VALUES
(3,'ひよこ',500,'動物');

SELECT * FROM products;
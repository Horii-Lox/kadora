CREATE UNIQUE INDEX idx_users_email ON users(email);

EXPLAIN SELECT * FROM users WHERE email = 'milly@example.com';
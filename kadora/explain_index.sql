CREATE UNIQUE INDEX idx_users_email ON users(email);

EXPLAIN SELECT * FROM users WHERE email = 'milly@example.com';

CREATE INDEX idx_users_age_name ON users(age, name);

CREATE INDEX idx_users_age_name ON users(age, name);

EXPLAIN SELECT * FROM users WHERE age = 25 AND name = 'Milly';
CREATE INDEX idx_users_email ON users(email);

SELECT * FROM users WHERE email = 'milly@example.com';
-- Development only. Log in with test1 / fivejars123 (the hash below is its bcrypt)
INSERT INTO users (id, username, password_hash, email, nickname)
VALUES (
        '67b6a5b7-a527-479d-81fd-8e5c11b025d8',
        'test1',
        '$2a$10$/dWg/DWnZFEtpdLXiD.DJOUUat0n6rriw6X/tgxpDZ1er2YmGQrmS',
        'test@example.com',
        'Tester'
    ) ON CONFLICT (username) DO UPDATE
SET password_hash = EXCLUDED.password_hash;

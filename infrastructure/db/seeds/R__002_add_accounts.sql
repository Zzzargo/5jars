-- 2 jars for the test user
-- The IDs are fixed so that running this file again doesn't add the jars twice
INSERT INTO jars (id, owner_id, name, coefficient, balance, color)
VALUES (
        '5a1f0c52-7f0e-4b7e-9d63-2f1c8e4b7a01',
        '67b6a5b7-a527-479d-81fd-8e5c11b025d8',
        'Savings',
        0.50,
        1500.00,
        'VIOLET'
    ),
    (
        '5a1f0c52-7f0e-4b7e-9d63-2f1c8e4b7a02',
        '67b6a5b7-a527-479d-81fd-8e5c11b025d8',
        'Food',
        0.50,
        300.00,
        'CORAL'
    ) ON CONFLICT (id) DO NOTHING;

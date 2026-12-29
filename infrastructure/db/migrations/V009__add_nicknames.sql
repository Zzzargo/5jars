-- The name shown in the UI. Existing users start with their username
ALTER TABLE users
ADD COLUMN nickname VARCHAR(50);
UPDATE users
SET nickname = username;
ALTER TABLE users
ALTER COLUMN nickname SET NOT NULL;

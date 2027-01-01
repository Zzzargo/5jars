-- Login tokens carry the version they were made with and work only while it's the current one.
-- Raising it, as when the password changes, logs the user out everywhere
ALTER TABLE users
ADD COLUMN token_version INTEGER NOT NULL DEFAULT 0;

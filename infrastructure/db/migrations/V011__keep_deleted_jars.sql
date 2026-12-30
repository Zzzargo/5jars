-- Deleted jars are only hidden, so their transactions can still be traced
ALTER TABLE jars
ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;
-- Money must not disappear along with a jar
ALTER TABLE jars
ADD CONSTRAINT jars_deleted_empty_check CHECK (
        deleted_at IS NULL
        OR balance = 0
    );
-- Erasing a user or a jar used to silently erase its history too. Now the database refuses to do it
ALTER TABLE jars
DROP CONSTRAINT accounts_owner_id_fkey,
ADD CONSTRAINT fk_jar_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE RESTRICT;
ALTER TABLE transactions
DROP CONSTRAINT fk_transaction_user,
ADD CONSTRAINT fk_transaction_user FOREIGN KEY (initiator_id) REFERENCES users(id) ON DELETE RESTRICT,
DROP CONSTRAINT fk_transaction_jar,
ADD CONSTRAINT fk_transaction_jar FOREIGN KEY (affected_jar_id) REFERENCES jars(id) ON DELETE RESTRICT;

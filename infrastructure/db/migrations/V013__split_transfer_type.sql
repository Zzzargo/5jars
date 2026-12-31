-- A transfer is saved as two transactions, one for each jar, linked by their correlation_id.
-- The type shows which way the money went. TRANSFER was never used, so there are no rows to convert
ALTER TYPE transaction_type
RENAME VALUE 'TRANSFER' TO 'TRANSFER_OUT';
ALTER TYPE transaction_type
ADD VALUE 'TRANSFER_IN';

-- Who changed what and when. Money operations are not here, they have their own table: transactions
CREATE TABLE audit_log (
    id UUID PRIMARY KEY DEFAULT uuidv7(),
    -- NULL when the system did it by itself
    actor_id UUID REFERENCES users(id) ON DELETE RESTRICT,
    -- Text instead of enums, so that new kinds of actions don't need a migration
    action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    -- Not a foreign key because it can point to different tables, depending on entity_type
    entity_id UUID NOT NULL,
    -- The relevant fields before and after the action. NULL when there is nothing to show, e.g. before a creation
    before JSONB,
    after JSONB,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_audit_entity ON audit_log(entity_type, entity_id, created_at DESC);
CREATE INDEX idx_audit_actor ON audit_log(actor_id, created_at DESC);
-- The log can only grow
CREATE FUNCTION reject_audit_log_change() RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'audit_log is append-only: % is not allowed', TG_OP;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER audit_log_append_only BEFORE
UPDATE OR DELETE OR TRUNCATE ON audit_log FOR EACH STATEMENT EXECUTE FUNCTION reject_audit_log_change();

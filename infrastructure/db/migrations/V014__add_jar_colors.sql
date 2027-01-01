-- The name of a color from the app's palette. Text instead of an enum, so that new colors don't need a migration
ALTER TABLE jars
ADD COLUMN color VARCHAR(20);
-- The colors the app already showed: by order of creation, without counting the deleted jars
UPDATE jars
SET color = (
        ARRAY ['VIOLET', 'CORAL', 'SKY', 'PINK', 'TEAL', 'SLATE', 'ORCHID', 'CLAY']
    ) [(numbered.position - 1) % 8 + 1]
FROM (
        SELECT id,
            ROW_NUMBER() OVER (
                PARTITION BY owner_id,
                deleted_at IS NULL
                ORDER BY created_at,
                    id
            ) AS position
        FROM jars
    ) AS numbered
WHERE jars.id = numbered.id;
ALTER TABLE jars
ALTER COLUMN color SET NOT NULL;

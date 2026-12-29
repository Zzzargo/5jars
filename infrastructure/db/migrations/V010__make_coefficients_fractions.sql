-- Coefficients are fractions: 0.1250 means 12.5%. Values above 1 were saved as percentages
ALTER TABLE jars
DROP CONSTRAINT accounts_coefficient_check;
ALTER TABLE jars
ALTER COLUMN coefficient TYPE NUMERIC(5, 4) USING CASE
    WHEN coefficient > 1 THEN coefficient / 100
    ELSE coefficient
END;
ALTER TABLE jars
ADD CONSTRAINT jars_coefficient_check CHECK (coefficient BETWEEN 0 AND 1);

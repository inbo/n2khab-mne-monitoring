
BEGIN;

DROP VIEW IF EXISTS "inbound"."VegetationDropdown" CASCADE;
CREATE VIEW "inbound"."VegetationDropdown" AS
SELECT *
FROM "metadata"."DropdownClasses"
WHERE table_reference = 'VegetationDropdown'
ORDER BY option_nr ASC
;

GRANT SELECT ON  "inbound"."VegetationDropdown"  TO  viewer_mnmdb;

COMMIT;

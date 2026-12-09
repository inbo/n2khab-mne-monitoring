BEGIN;

DROP VIEW IF EXISTS "inbound"."DPMClassDropdown" CASCADE;
CREATE VIEW "inbound"."DPMClassDropdown" AS
SELECT *
FROM "metadata"."DropdownClasses"
WHERE table_reference = 'DPMClassDropdown'
ORDER BY option_nr ASC
;

GRANT SELECT ON  "inbound"."DPMClassDropdown"  TO  viewer_mnmdb;

COMMIT;

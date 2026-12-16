
SET standard_conforming_strings = ON;
-- SET search_path TO pg_catalog,public,"metadata";

BEGIN;
DROP TABLE IF EXISTS "metadata"."DropdownClasses" CASCADE;

CREATE TABLE "metadata"."DropdownClasses"()

;

COMMENT ON TABLE "metadata"."DropdownClasses" IS E'classes used in dropdown fields, e.g. of vegetation coverage';

ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN dropdownclass_id int NOT NULL PRIMARY KEY;
COMMENT ON COLUMN "metadata"."DropdownClasses".dropdownclass_id IS E'dropdown class index (technical)';

ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN table_reference varchar;
COMMENT ON COLUMN "metadata"."DropdownClasses".table_reference IS E'filtering in views: for which table/view are this particular subset of dropdown options';

ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN option_nr int NOT NULL CHECK (option_nr >= 0);
COMMENT ON COLUMN "metadata"."DropdownClasses".option_nr IS E'ordering and referencing selections in a list';

ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN label varchar NOT NULL;
COMMENT ON COLUMN "metadata"."DropdownClasses".label IS E'label corresponding to the selection option';

ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN value double precision;
COMMENT ON COLUMN "metadata"."DropdownClasses".value IS E'a value associated with this group/category';


-- sequence dropdownclass_id
CREATE SEQUENCE "metadata".seq_dropdownclass_id
INCREMENT BY 1
MINVALUE 0
MAXVALUE 2147483647
START WITH 1
CACHE 1
NO CYCLE
OWNED BY "metadata"."DropdownClasses".dropdownclass_id;
ALTER TABLE "metadata"."DropdownClasses" ALTER COLUMN dropdownclass_id
 SET DEFAULT nextval('metadata.seq_dropdownclass_id'::regclass);

GRANT USAGE ON SEQUENCE "metadata"."seq_dropdownclass_id" TO viewer_mnmdb;

GRANT SELECT ON SEQUENCE "metadata"."seq_dropdownclass_id" TO viewer_mnmdb;

GRANT SELECT ON "metadata"."DropdownClasses" TO viewer_mnmdb;


/* === OBSOLETE application: VegetationCoverageDropdown ===
INSERT INTO "metadata"."DropdownClasses" (table_reference,option_nr,label,value) VALUES
('VegetationCoverageDropdown', 1, 'Klasse 1 (0%)', 0),
('VegetationCoverageDropdown', 2, 'Klasse 2 (1-25%)', 0.13),
('VegetationCoverageDropdown', 3, 'Klasse 3 (25-50%)', 0.375),
('VegetationCoverageDropdown', 4, 'Klasse 4 (50-75%)', 0.625),
('VegetationCoverageDropdown', 5, 'Klasse 5 (75-99%)', 0.87),
('VegetationCoverageDropdown', 6, 'Klasse 6 (100%)', 1);


-- DROP VIEW IF EXISTS "inbound"."VegetationDropdown" CASCADE;
DROP VIEW IF EXISTS "inbound"."VegetationCoverageDropdown" CASCADE;
CREATE VIEW "inbound"."VegetationCoverageDropdown" AS
SELECT *
FROM "metadata"."DropdownClasses"
WHERE table_reference = 'VegetationCoverageDropdown'
ORDER BY option_nr ASC
;

GRANT SELECT ON  "inbound"."VegetationCoverageDropdown"  TO  viewer_mnmdb;
*/


ABORT; -- deployed 20261215

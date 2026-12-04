BEGIN;

UPDATE "inbound"."LenticVisits"
SET show_vegetation_period_forms = TRUE
WHERE date_start >= '2027-04-01'
AND date_start < '2027-11-01'
;


ALTER TABLE "inbound"."LenticVisits" ADD COLUMN submerged_coverage_sp integer CHECK (submerged_coverage_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".submerged_coverage_sp IS E'coverage with submersive plants';

ALTER TABLE "inbound"."LenticVisits" ADD COLUMN shading integer;
COMMENT ON COLUMN "inbound"."LenticVisits".shading IS E'percantage shading of the water surface (estimated, noon)';

ALTER TABLE "inbound"."LenticVisits" ADD COLUMN hemispheric_photo varchar;
COMMENT ON COLUMN "inbound"."LenticVisits".hemispheric_photo IS E'hemispheric photo to estimate aerial situation of the sample unit';

ALTER TABLE "inbound"."LenticVisits" ADD COLUMN other_plankton varchar;
COMMENT ON COLUMN "inbound"."LenticVisits".other_plankton IS E'other floating stuff: zooplankton, macro-invertebrates, weird phytoplankton, whales';



DELETE FROM "metadata"."DropdownClasses";
ALTER TABLE "metadata"."DropdownClasses" DROP COLUMN option_nr CASCADE;
ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN option_nr int NOT NULL CHECK (option_nr >= 0);


INSERT INTO "metadata"."DropdownClasses" (table_reference,option_nr,label) VALUES
('DPMClassDropdown', 0, 'geen'),
('DPMClassDropdown', 1, 'weinig'),
('DPMClassDropdown', 2, 'matig'),
('DPMClassDropdown', 3, 'veel')
;

DROP VIEW IF EXISTS "inbound"."DPMClassDropdown" CASCADE;
CREATE VIEW "inbound"."DPMClassDropdown" AS
SELECT *
FROM "metadata"."DropdownClasses"
WHERE table_reference = 'DPMClassDropdown'
ORDER BY option_nr ASC
;

GRANT SELECT ON  "inbound"."DPMClassDropdown"  TO  viewer_mnmdb;



-- re-create FieldWork View!

COMMIT;

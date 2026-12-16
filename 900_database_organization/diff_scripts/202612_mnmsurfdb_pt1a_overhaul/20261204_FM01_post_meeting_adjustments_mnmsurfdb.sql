BEGIN;

-- update visibility filter for fields only shown in spring/summer
UPDATE "inbound"."LenticVisits"
SET show_vegetation_period_forms = TRUE
WHERE date_start >= '2027-04-01'
AND date_start < '2027-11-01'
;

-- extra fields missed on the first iteration or decided upon during 04/12 meeting
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN submerged_coverage_sp integer CHECK (submerged_coverage_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".submerged_coverage_sp IS E'coverage with submersive plants';

ALTER TABLE "inbound"."LenticVisits" ADD COLUMN shading integer;
COMMENT ON COLUMN "inbound"."LenticVisits".shading IS E'percantage shading of the water surface (estimated, noon)';

ALTER TABLE "inbound"."LenticVisits" ADD COLUMN hemispheric_photo varchar;
COMMENT ON COLUMN "inbound"."LenticVisits".hemispheric_photo IS E'hemispheric photo to estimate aerial situation of the sample unit';

ALTER TABLE "inbound"."LenticVisits" ADD COLUMN other_plankton varchar;
COMMENT ON COLUMN "inbound"."LenticVisits".other_plankton IS E'other floating stuff: zooplankton, macro-invertebrates, weird phytoplankton, whales';


-- Dropdowns
-- remove obsolete `VegetationDropdown` data
-- ==> removed data insert from previous diff script
-- DELETE FROM "metadata"."DropdownClasses" WHERE table_reference = 'VegetationDropdown';
-- DELETE FROM "metadata"."DropdownClasses" WHERE table_reference = 'VegetationCoverageDropdown';


-- add a check to the 'option_nr' -> moved to original creation
-- ALTER TABLE "metadata"."DropdownClasses" DROP COLUMN option_nr CASCADE;
-- ALTER TABLE "metadata"."DropdownClasses" ADD COLUMN option_nr int NOT NULL CHECK (option_nr >= 0);

-- insert new data for dropdown on "inbound"."UnitObservations".organic_material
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

COMMENT ON COLUMN "inbound"."UnitObservations".organic_material IS E'(weinig, matig, veel) rough estimate of organic input load by Decomposable Plant Material (DPM)';


-- re-create FieldWork View!

ABORT; -- deployed 20261215

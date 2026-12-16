BEGIN;

ALTER TABLE "inbound"."UnitObservations" ADD COLUMN dried_up boolean;
COMMENT ON COLUMN "inbound"."UnitObservations".dried_up IS E'flag pools which were in dried up state at the time of observation';


-- only four update; there should be 10!
-- -> UnitObservations with those visit_id's were not created in the first place
WITH dry_observations AS (
  SELECT
    visit_id,
    lenticvisit_id,
    grts_address,
    date_start,
    date_visit,
    notes
  FROM "inbound"."LenticVisits"
  WHERE notes LIKE '%droog%'
)
UPDATE "inbound"."UnitObservations"
SET dried_up = TRUE,
  notes = CASE WHEN notes LIKE '%202612 FM inferred%'
    THEN notes ELSE
      CASE WHEN notes IS NULL
      THEN '[202612 FM inferred dried_up from note]'
      ELSE notes || ' [202612 FM inferred dried_up from note]'
      END
    END
WHERE visit_id IN (
SELECT DISTINCT visit_id FROM dry_observations
);



/*
Some visits never got to the UnitObservation form due to dryup
*/
 INSERT INTO "inbound"."UnitObservations" (
  teammember_id,
  date_visit,
  location,
  grts_address,
  is_linked_to_visit,
  visit_id,
  notes,
  wkb_geometry,
  dried_up
 )
SELECT
  VIS.teammember_id,
  VIS.date_visit,
  CAST( VIS.grts_address AS varchar) AS location,
  VIS.grts_address,
  TRUE AS is_linked_to_visit,
  VIS.visit_id,
  '[202612 FM inferred dried_up from note]' AS notes,
  LOC.wkb_geometry,
  TRUE AS dried_up
  -- UOBS.dried_up
FROM "inbound"."LenticVisits" AS VIS
LEFT JOIN "inbound"."UnitObservations" UOBS
  ON UOBS.visit_id = VIS.visit_id
LEFT JOIN "metadata"."Locations" AS LOC
  ON LOC.location_id = VIS.location_id
WHERE VIS.notes LIKE '%droog%'
  AND UOBS.dried_up IS NULL
  AND UOBS.unitobservation_id IS NULL
;

/*
SELECT *
FROM "inbound"."UnitObservations" UOBS
WHERE notes LIKE '%202612 FM inferred%'
;
*/


ABORT; -- deployed 20261215

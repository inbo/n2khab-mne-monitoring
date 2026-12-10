BEGIN;

ALTER TABLE "inbound"."UnitObservations" ADD COLUMN dried_up boolean;
COMMENT ON COLUMN "inbound"."UnitObservations".dried_up IS E'flag pools which were in dried up state at the time of observation';


-- ISSUE: only four update; there should be 10!
-- -> select for `visit_id` fails even after re-link keys

WITH dry_observations AS (
  SELECT
    visit_id,
    grts_address,
    date_start,
    date_visit,
    notes
  FROM "inbound"."LenticVisits"
  WHERE notes LIKE '%droog%'
)
UPDATE "inbound"."UnitObservations"
SET dried_up = TRUE
WHERE visit_id IN (SELECT DISTINCT visit_id FROM dry_observations)
;


WITH dry_visits_no_observations AS (
  SELECT DISTINCT
    visit_id,
    grts_address,
    date_start,
    date_visit,
    notes
  FROM "inbound"."LenticVisits"
  WHERE (notes LIKE '%droog%')
    AND TRUE OR (visit_id NOT IN (
      SELECT DISTINCT visit_id
      FROM "inbound"."UnitObservations"
    ))
)
SELECT DISTINCT visit_id
FROM dry_visits_no_observations
;

      SELECT DISTINCT visit_id
      FROM "inbound"."UnitObservations"
      WHERE dried_up

/*
 INSERT INTO "inbound"."UnitObservations" (
  teammember_id,
  date_visit,
  location,
  grts_address,
  is_linked_to_visit,
  visit_id,
  wkb_geometry,
  dry_up
 )
*/
 SELECT
  teammember_id,
  datetime_visit::date AS date_visit,
  CAST( grts_address AS varchar) AS location,
  grts_address AS grts_address,
  TRUE AS is_linked_to_visit,
  visit_id,
  wkb_geometry,
  TRUE AS dry_up
FROM "inbound"."LenticVisits"
WHERE (notes LIKE '%droog%')
  AND (visit_id NOT IN (
    SELECT DISTINCT visit_id
    FROM "inbound"."UnitObservations"
  ))
;

COMMIT;

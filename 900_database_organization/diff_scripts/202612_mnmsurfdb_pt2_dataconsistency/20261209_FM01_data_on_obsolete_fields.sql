
BEGIN;


-- TO BACKUP
DROP TABLE IF EXISTS "archive"."ObsoleteVisitFields2026Q4";
CREATE TABLE "archive"."ObsoleteVisitFields2026Q4"
AS SELECT
  LVIS.grts_address,
  LVIS.stratums,
  LVIS.activity_group_id,
  LVIS.date_start,
  LVIS.log_user,
  LVIS.log_update,
  LVIS.teammember_id,
  LVIS.datetime_visit,
  CASE WHEN datetime_visit IS NULL THEN UOBS.date_visit ELSE datetime_visit::date END AS date_visit,
  LVIS.watertemperature_celsius,
  LVIS.sample_ph,
  LVIS.electric_conductivity_mus_cm,
  LVIS.dissolved_oxygen_mg_l,
  LVIS.dissolved_oxygen_percent,
  LVIS.color,
  LVIS.smell,
  LVIS.zooplankton,
  LVIS.macroinvertebrates,
  UOBS.shading,
  UOBS.max_depth_cm,
  UOBS.connectivity,
  UOBS.seep_influence,
  UOBS.leaf_deposition,
  UOBS.submers_coverage,
  UOBS.submers_pvi,
  UOBS.metaphyton_unit
FROM "inbound"."UnitObservations" AS UOBS
LEFT OUTER JOIN "inbound"."LenticVisits" AS LVIS
  ON LVIS.visit_id = UOBS.visit_id
WHERE (LVIS.visit_id IS NULL)
   OR (UOBS.visit_id IS NULL)
   OR (UOBS.visit_id = LVIS.visit_id)
ORDER BY date_visit ASC
;

GRANT SELECT ON "archive"."ObsoleteVisitFields2026Q4" TO viewer_mnmdb;

-- also COPY these to a backup file
\COPY (
SELECT
  LVIS.grts_address,
  LVIS.stratums,
  LVIS.activity_group_id,
  LVIS.date_start,
  LVIS.log_user,
  LVIS.log_update,
  LVIS.teammember_id,
  LVIS.datetime_visit,
  CASE WHEN datetime_visit IS NULL THEN UOBS.date_visit ELSE datetime_visit::date END AS date_visit,
  LVIS.watertemperature_celsius,
  LVIS.sample_ph,
  LVIS.electric_conductivity_mus_cm,
  LVIS.dissolved_oxygen_mg_l,
  LVIS.dissolved_oxygen_percent,
  LVIS.color,
  LVIS.smell,
  LVIS.zooplankton,
  LVIS.macroinvertebrates,
  UOBS.shading,
  UOBS.max_depth_cm,
  UOBS.connectivity,
  UOBS.seep_influence,
  UOBS.leaf_deposition,
  UOBS.submers_coverage,
  UOBS.submers_pvi,
  UOBS.metaphyton_unit
FROM "inbound"."UnitObservations" AS UOBS
LEFT OUTER JOIN "inbound"."LenticVisits" AS LVIS
  ON LVIS.visit_id = UOBS.visit_id
WHERE (LVIS.visit_id IS NULL)
   OR (UOBS.visit_id IS NULL)
   OR (UOBS.visit_id = LVIS.visit_id)
ORDER BY date_visit ASC
) TO 'backups/20261211_overhaul_mnmsurfdb_obsoletefields.csv' With CSV DELIMITER ',' HEADER
;


-- TO NOTES || via string concatenation
-- SELECT DISTINCT current FROM "inbound"."MeteorolObservations";
-- SELECT DISTINCT prior_48h FROM "inbound"."MeteorolObservations";
-- SELECT DISTINCT airtemperature_celsius FROM "inbound"."MeteorolObservations";

WITH combine_notes AS (
  SELECT
    meteorolobservation_id,
    notes IS NULL AS no_notes,
    -- CASE WHEN current IS NULL THEN '' ELSE current || '//' END AS current,
    -- CASE WHEN prior_48h IS NULL THEN '' ELSE current || '//' END AS prior_48h,
    -- CASE WHEN airtemperature_celsius IS NULL THEN '' ELSE airtemperature_celsius || '°C' END AS airtemperature_celsius,
    CASE WHEN notes LIKE '%202612%'
    THEN notes
    ELSE
      CASE WHEN notes IS NULL
        THEN '[202612] '
        ELSE notes || '; [202612] '
      END ||
      CASE WHEN current IS NULL THEN '' ELSE current ||
        CASE WHEN (prior_48h IS NULL AND airtemperature_celsius IS NULL) THEN '' ELSE ' // ' END
      END ||
      CASE WHEN prior_48h IS NULL THEN '' ELSE '48h<: ' || prior_48h ||
        CASE WHEN airtemperature_celsius IS NULL THEN '' ELSE ' // ' END
      END ||
      CASE WHEN airtemperature_celsius IS NULL THEN '' ELSE 'T@' || to_char("date_visit", 'YYYYMMDD: ')  || airtemperature_celsius || '°C' END
      END
    AS new_notes
  FROM (
    SELECT
      meteorolobservation_id,
      date_visit,
      notes,
      NULLIF(TRIM("current"), '') AS current,
      NULLIF(TRIM(prior_48h), '') AS prior_48h,
      airtemperature_celsius
    FROM "inbound"."MeteorolObservations"
  ) AS weather
  WHERE (current IS NOT NULL
    OR prior_48h IS NOT NULL
    OR (airtemperature_celsius IS NOT NULL)
  )
)
UPDATE "inbound"."MeteorolObservations" AS MOBS
  SET notes = combine_notes.new_notes
FROM combine_notes
 WHERE MOBS.meteorolobservation_id = combine_notes.meteorolobservation_id
;




-- TO DROP - NEVER USED
-- SELECT DISTINCT hemispheric_photo FROM "inbound"."UnitObservations";
-- SELECT DISTINCT ice_layer_cm FROM "inbound"."MeteorolObservations";
--
-- TO DROP - PHASE OUT BACKED UP
--
--  LVIS.watertemperature_celsius
--  LVIS.sample_ph
--  LVIS.electric_conductivity_mus_cm
--  LVIS.dissolved_oxygen_mg_l
--  LVIS.dissolved_oxygen_percent
--  LVIS.color
--  LVIS.smell
--  LVIS.zooplankton
--  LVIS.macroinvertebrates
--
--  UOBS.emispheric_photo
--  UOBS.ce_layer_cm
--  UOBS.shading
--  UOBS.max_depth_cm
--  UOBS.connectivity
--  UOBS.seep_influence
--  UOBS.leaf_deposition
--  UOBS.submers_coverage
--  UOBS.submers_pvi
--  UOBS.metaphyton_unit
--
--  MOBS.current
--  MOBS.prior_48h
--  MOBS.airtemperature_celsius
--
-- Note that the actual drops will happen on another PR

ABORT; -- deployed 20261215

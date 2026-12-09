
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



-- TO NOTES || via string concatenation
-- SELECT DISTINCT current FROM "inbound"."MeteorolObservations";
-- SELECT DISTINCT prior_48h FROM "inbound"."MeteorolObservations";
-- SELECT DISTINCT airtemperature_celsius FROM "inbound"."MeteorolObservations";


-- TO DROP
-- SELECT DISTINCT hemispheric_photo FROM "inbound"."UnitObservations";
-- SELECT DISTINCT ice_layer_cm FROM "inbound"."MeteorolObservations";
--
-- plus all the ones above

COMMIT;

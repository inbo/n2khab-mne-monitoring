BEGIN;


ALTER TABLE "outbound"."LocationInfos" ADD COLUMN location_cluster varchar;
COMMENT ON COLUMN "outbound"."LocationInfos".location_cluster IS E'used for organizing field work (location groups, distributed workforce)';

COMMENT ON COLUMN "outbound"."LocationInfos".crassula_was_here IS E'flag aquatic units which are home to invasive Crassula helmsii';

ALTER TABLE "outbound"."LocationInfos" ADD COLUMN amphibia boolean;
COMMENT ON COLUMN "outbound"."LocationInfos".amphibia IS E'flag aquatic units which require extra protection of amphibia';

ALTER TABLE "inbound"."Visits" ADD COLUMN courier_service boolean;
COMMENT ON COLUMN "inbound"."Visits".courier_service IS E'require courier service to transport samples';


INSERT INTO "metadata"."Protocols"
  (protocol_code, protocol_version, protocol_label, title, language, theme, manager, mnm_scheme, is_published)
VALUES
  ('spp-005-nl', '2026.surf1', 'spp-005-nl 2027.Q1', 'placeholder protocol for SURFLENTDATACOLL', 'nl', 'mnm', 'Niels De Troyer', 'ow', FALSE)
;

UPDATE "metadata"."ActivityGroups"
SET protocol_id = (
  SELECT DISTINCT protocol_id FROM "metadata"."Protocols" WHERE protocol_label = 'spp-005-nl 2027.Q1' LIMIT 1
)
WHERE activity_group = 'SURFLENTDATACOLL'
;

/* SELECT DISTINCT equipment, COUNT(*) AS n FROM */
UPDATE
"inbound"."LenticVisits"
SET equipment = 'wadend'
WHERE lower(equipment) IN ('wadend', 'waadpak')
/* GROUP BY equipment */
; -- 65




DROP VIEW IF EXISTS "inbound"."FieldWork" CASCADE;
CREATE VIEW "inbound"."FieldWork" AS
SELECT
  LOC.*,
  ARRAY_TO_STRING(VISIT.stratums, ', ')::varchar AS strata,
  VISIT.activity_group_id,
  CAL.activity_rank,
  CAL.date_suggested AS date_start,
  VISIT.teammember_assigned,
  CASE WHEN (VISIT.date_visit_planned IS NULL) THEN FALSE ELSE CAL.done_planning END AS is_scheduled,
  VISIT.date_visit_planned,
  VISIT.date_visit_planned - current_date AS days_to_visit,
  CAL.date_end - current_date AS days_to_deadline,
  VISIT.preparation_notes,
    VISIT.show_vegetation_period_forms,
  INFO.locationinfo_id,
  INFO.accessibility_inaccessible,
  INFO.accessibility_revisit,
  INFO.landowner,
  INFO.equipment_recommendations,
  INFO.is_secret_location,
    INFO.crassula_was_here,
    INFO.location_cluster,
    INFO.amphibia,
  LOCEVAL.loceval_date,
  LOCEVAL.loceval_name,
  LOCEVAL.type_assessed,
  LOCEVAL.type_is_absent,
  LOCEVAL.loceval_photo,
  LOCEVAL.loceval_notes,
  ACT.activity_group,
  ACT.is_field_activity,
  ACT.is_surf_activity,
  ACT.default_protocol_id,
  VISIT.visit_id,
  VISIT.teammember_id,
  VISIT.datetime_visit,
  VISIT.protocol_id,
    VISIT.courier_service,
  VISIT.notes,
  VISIT.photo,
  VISIT.issues,
  VISIT.sampling_done,
  VISIT.visit_done,
  VISIT.lenticvisit_id,
  VISIT.loticvisit_id,
  (VISIT.lenticvisit_id IS NOT NULL) AS show_lenticvisits,
  (VISIT.loticvisit_id IS NOT NULL) AS show_loticvisits,
  VISIT.equipment,
   VISIT.chlorophytae_presence_sp,
    VISIT.chlorophytae_presence_sp AS chlorophytae_presence,
    VISIT.coverage_rate_sp,
    VISIT.submerged_coverage_sp,
    VISIT.submerged_pvi_sp,
    VISIT.emergents_sp,
    VISIT.float_nymphaeids_sp,
    VISIT.float_pleustophytes_sp,
    VISIT.metaphyton_sp,
   VISIT.chlorophytae_notes_sp,
    VISIT.chlorophytae_notes_sp AS chlorophytae_specification,
  VISIT.float_layer,
  VISIT.waterdepth_samplingpoint_cm,
  VISIT.secchi_depth_cm,
  VISIT.clear_to_bottom,
  VISIT.sludge_thickness,
  VISIT.waterlevel_elevation_mtaw,
    VISIT.shading,
    VISIT.hemispheric_photo,
    VISIT.issue_waterlevel_accuracy,
    VISIT.ice_layer_is_present,
  VISIT.sample_notes,
  VISIT.project_code,
  VISIT.recipient_code,
  VISIT.sample_contamination,
  VISIT.sample_contamination_reason,
  VISIT.sneller_cm,
    VISIT.noteworthy_color_or_smell,
    VISIT.other_plankton,
  VISIT.xphoto_sample,
  VISIT.meandering,
  VISIT.flowvel,
  VISIT.flowvel_method,
  VISIT.barriers,
  VISIT.current_pits,
   (TRUE OR VISIT.link_observation_unit) AS link_observation_unit,
  UOBS.unitobservation_id,
  UOBS.notes AS unit_notes,
  UOBS.alert AS unit_alert,
  UOBS.photo AS unit_photo,
    UOBS.chlorophytae_presence_unit,
    UOBS.coverage_rate_unit,
    UOBS.emergents_unit,
    UOBS.float_nymphaeids_unit,
    UOBS.float_pleustophytes_unit,
    UOBS.chlorophytae_notes_unit,
  UOBS.organic_material,
    UOBS.dried_up,
   (TRUE OR VISIT.link_observation_perturbation) AS link_observation_perturbation,
  POBS.perturbationobservation_id,
  POBS.notes AS perturbation_notes,
  POBS.alert AS perturbation_alert,
  POBS.photo AS perturbation_photo,
  POBS.other_perturbations,
  POBS.cow_pats,
  POBS.other_animal_manure,
  POBS.grazers,
  POBS.trampling,
  POBS.intense_livestock_farming,
  POBS.agriculture_nearby,
  POBS.recent_fertilization_nearby,
  POBS.busy_roads_nearby,
  POBS.industry_nearby,
  POBS.fish,
  POBS.birds,
  POBS.bird_droppings,
  POBS.beaver,
  POBS.invasive_species,
  POBS.bank_reinforcement,
  POBS.drainage_structures,
  POBS.fencing,
   (TRUE OR VISIT.link_observation_meteorology) AS link_observation_meteorology,
  MOBS.meteorolobservation_id,
  MOBS.notes AS meteo_notes,
  MOBS.alert AS meteo_alert,
  MOBS.photo AS meteo_photo,
  MOBS.exceptional,
  MOBS.precipitation,
  MOBS.precipitation_specify,
  MOBS.precipitation_intensity,
  MOBS.overcast,
  MOBS.wind,
  CASE WHEN
      (VISIT.issues IS TRUE)
    THEN 'issues'
    ELSE (
      CASE WHEN (VISIT.visit_done IS TRUE)
      THEN 'done'
      ELSE 'todo'
      END)
    END AS status,
  CASE WHEN VISIT.visit_done
      THEN '[✓] '
      ELSE '[_] '
      END ||
    CASE WHEN INFO.location_cluster IS NULL
      THEN ACT.activity_group
      ELSE INFO.location_cluster
    END ||
    CASE WHEN
      (VISIT.date_visit_planned IS NOT NULL)
    THEN ' (' || TO_CHAR(VISIT.date_visit_planned, 'yyyy-mm-dd') || ')'
    ELSE ''
    END AS label
FROM (
  SELECT *
  FROM ONLY "inbound"."Visits"
  NATURAL FULL JOIN "inbound"."LenticVisits"
  NATURAL FULL JOIN "inbound"."LoticVisits"
  NATURAL FULL JOIN "inbound"."OtherVisits"
) AS VISIT
LEFT JOIN "metadata"."Locations" AS LOC
  ON LOC.location_id = VISIT.location_id
LEFT JOIN "outbound"."LocationInfos" AS INFO
  ON INFO.location_id = VISIT.location_id
LEFT JOIN (
    SELECT
      grts_address, date_start, activity_group_id, matching_occasion, visit_id,
      ARRAY_AGG(DISTINCT stratum ORDER BY stratum) AS stratums,
      ARRAY_AGG(DISTINCT sampleunit_id ORDER BY sampleunit_id) AS sampleunit_ids,
      ARRAY_AGG(DISTINCT fieldcalendar_id ORDER BY fieldcalendar_id) AS fieldcalendar_ids,
      MIN(activity_rank) AS activity_rank,
      MIN(date_suggested) AS date_suggested,
      MIN(priority) AS priority,
      MIN(date_end) AS date_end,
      BOOL_AND(excluded) AS excluded,
      BOOL_AND(archive_version_id IS NULL) AS fcal_not_archived,
      BOOL_OR(done_planning) AS done_planning
    FROM "outbound"."FieldCalendars"
    WHERE (archive_version_id IS NULL) AND (NOT excluded) AND (NOT wait_any)
    GROUP BY grts_address, date_start, activity_group_id, matching_occasion, visit_id
  ) AS CAL
  ON CAL.visit_id = VISIT.visit_id
LEFT JOIN (
  SELECT
    activity_group_id,
    activity_group,
    is_field_activity,
    is_surf_activity,
    protocol_id AS default_protocol_id
  FROM "metadata"."ActivityGroups"
  WHERE is_surf_activity
  ) AS ACT
  ON ACT.activity_group_id = VISIT.activity_group_id
LEFT JOIN (
  SELECT DISTINCT
    grts_address,
    ARRAY_AGG(DISTINCT type_planned) AS type_planned,
    ARRAY_AGG(DISTINCT sampleunit_id) AS sampleunit_ids,
    STRING_AGG(DISTINCT eval_name, ',') AS loceval_name,
    MAX(loceval_date) AS loceval_date,
    ARRAY_AGG(DISTINCT type_assessed) AS type_assessed,
    BOOL_AND(type_is_absent) AS type_is_absent,
    STRING_AGG(CASE WHEN notes IS NULL THEN '' ELSE notes END, '; ') AS loceval_notes,
    STRING_AGG(DISTINCT photo, ', ') AS loceval_photo
  FROM(
    SELECT DISTINCT
      grts_address,
      sampleunit_id,
      MAX(eval_date) AS latest_visit,
      eval_date AS loceval_date,
      eval_name,
      COALESCE(n2k_type, type) AS type_planned,
      type_assessed,
      type_is_absent,
      notes,
      photo
    FROM "transfer"."LocationEvaluations" AS LE
    LEFT JOIN (
      SELECT DISTINCT stratum AS n2k_stratum, type AS n2k_type
      FROM "metadata"."N2kHabStrata"
      GROUP BY stratum, type
      ) AS STRATA
        ON LE.type = STRATA.n2k_stratum
    WHERE eval_source = 'loceval'
    GROUP BY grts_address,
      sampleunit_id,
      eval_date,
      eval_name,
      type,
      n2k_type,
      type_assessed,
      type_is_absent,
      notes,
      photo
    ORDER BY grts_address, type_planned
  ) WHERE loceval_date = latest_visit
    AND type_assessed = type_planned
    AND ((notes IS NOT NULL) OR (photo IS NOT NULL) OR (type_assessed IS NOT NULL))
  GROUP BY grts_address
) AS LOCEVAL
  ON VISIT.sampleunit_ids && LOCEVAL.sampleunit_ids
LEFT JOIN "inbound"."UnitObservations" AS UOBS
  ON (VISIT.visit_id = UOBS.visit_id)
LEFT JOIN "inbound"."PerturbationObservations" AS POBS
  ON (VISIT.visit_id = POBS.visit_id)
LEFT JOIN "inbound"."MeteorolObservations" AS MOBS
  ON (VISIT.visit_id = MOBS.visit_id)
WHERE TRUE
  AND (VISIT.date_visit_planned IS NOT NULL)
  AND (CAL.done_planning)
  AND ((CAL.excluded IS NULL) OR (NOT CAL.excluded))
  AND (ACT.activity_group IS NOT NULL)
  AND (VISIT.visit_done OR (CAL.fcal_not_archived))
  AND (VISIT.visit_done OR (VISIT.archive_version_id IS NULL))
;


-- https://stackoverflow.com/q/44005446
DROP RULE IF EXISTS FieldWork_upd0 ON "inbound"."FieldWork";
CREATE RULE FieldWork_upd0 AS
ON UPDATE TO "inbound"."FieldWork"
DO INSTEAD NOTHING
;

DROP RULE IF EXISTS FieldWork_upd_VIS ON "inbound"."FieldWork";
CREATE RULE FieldWork_upd_VIS AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."Visits"
 SET
    show_vegetation_period_forms = NEW.show_vegetation_period_forms,
  teammember_id = NEW.teammember_id,
  datetime_visit = NEW.datetime_visit,
  protocol_id = NEW.protocol_id,
  courier_service = NEW.courier_service,
  notes = NEW.notes,
  photo = NEW.photo,
  issues = NEW.issues,
  sampling_done = NEW.sampling_done,
  visit_done = NEW.visit_done,
  link_observation_unit = NEW.link_observation_unit,
  link_observation_perturbation = NEW.link_observation_perturbation,
  link_observation_meteorology = NEW.link_observation_meteorology
 WHERE visit_id = OLD.visit_id
;


DROP RULE IF EXISTS FieldWork_upd_LENTIC ON "inbound"."FieldWork";
CREATE RULE FieldWork_upd_LENTIC AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."LenticVisits"
 SET
  equipment = NEW.equipment,
   chlorophytae_presence_sp = NEW.chlorophytae_presence_sp,
    coverage_rate_sp = NEW.coverage_rate_sp,
    submerged_coverage_sp = NEW.submerged_coverage_sp,
    submerged_pvi_sp = NEW.submerged_pvi_sp,
    emergents_sp = NEW.emergents_sp,
    float_nymphaeids_sp = NEW.float_nymphaeids_sp,
    float_pleustophytes_sp = NEW.float_pleustophytes_sp,
    metaphyton_sp = NEW.metaphyton_sp,
   chlorophytae_notes_sp = NEW.chlorophytae_notes_sp,
  float_layer = NEW.float_layer,
  waterdepth_samplingpoint_cm = NEW.waterdepth_samplingpoint_cm,
  secchi_depth_cm = NEW.secchi_depth_cm,
  clear_to_bottom = NEW.clear_to_bottom,
  sludge_thickness = NEW.sludge_thickness,
  waterlevel_elevation_mtaw = NEW.waterlevel_elevation_mtaw,
    shading = NEW.shading,
    hemispheric_photo = NEW.hemispheric_photo,
    issue_waterlevel_accuracy = NEW.issue_waterlevel_accuracy,
    ice_layer_is_present = NEW.ice_layer_is_present,
  sample_notes = NEW.sample_notes,
  project_code = NEW.project_code,
  recipient_code = NEW.recipient_code,
  sample_contamination = NEW.sample_contamination,
  sample_contamination_reason = NEW.sample_contamination_reason,
  sneller_cm = NEW.sneller_cm,
    noteworthy_color_or_smell = NEW.noteworthy_color_or_smell,
    other_plankton = NEW.other_plankton,
    xphoto_sample = NEW.xphoto_sample
 WHERE lenticvisit_id = OLD.lenticvisit_id
   AND visit_id = OLD.visit_id
   AND lenticvisit_id IS NOT NULL
;

-- TODO
DROP RULE IF EXISTS FieldWork_upd_LOTIC ON "inbound"."FieldWork";
CREATE RULE FieldWork_upd_LOTIC AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."LoticVisits"
 SET
  visit_done = NEW.visit_done
 WHERE loticvisit_id = OLD.loticvisit_id
   AND visit_id = OLD.visit_id
   AND loticvisit_id IS NOT NULL
;

DROP RULE IF EXISTS FieldWork_upd_INFO ON "inbound"."FieldWork";
CREATE RULE FieldWork_upd_INFO AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "outbound"."LocationInfos"
 SET
  accessibility_inaccessible = NEW.accessibility_inaccessible,
  accessibility_revisit = NEW.accessibility_revisit,
  equipment_recommendations = NEW.equipment_recommendations,
  is_secret_location = NEW.is_secret_location,
  crassula_was_here = NEW.crassula_was_here,
    location_cluster = NEW.location_cluster,
    amphibia = NEW.amphibia
 WHERE locationinfo_id = OLD.locationinfo_id
;


DROP RULE IF EXISTS fieldwork_ins_UOBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_ins_UOBS AS
ON UPDATE TO "inbound"."FieldWork"
WHERE (NEW.unitobservation_id IS NULL
  AND NEW.link_observation_unit)
DO ALSO
 INSERT INTO "inbound"."UnitObservations" (
  teammember_id,
  date_visit,
  location,
  grts_address,
  is_linked_to_visit,
  visit_id,
  wkb_geometry,
  notes,
  alert,
  photo,
    chlorophytae_presence_unit,
  coverage_rate_unit,
  emergents_unit,
  float_nymphaeids_unit,
  float_pleustophytes_unit,
    chlorophytae_notes_unit,
  organic_material,
  dried_up
 ) VALUES (
  NEW.teammember_id,
  NEW.datetime_visit::date,
  CAST( NEW.grts_address AS varchar),
  NEW.grts_address,
  TRUE,
  NEW.visit_id,
  NEW.wkb_geometry,
  NEW.unit_notes,
  NEW.unit_alert,
  NEW.unit_photo,
    NEW.chlorophytae_presence_unit,
   NEW.coverage_rate_unit,
   NEW.emergents_unit,
   NEW.float_nymphaeids_unit,
   NEW.float_pleustophytes_unit,
    NEW.chlorophytae_notes_unit,
  NEW.organic_material,
  NEW.dried_up
 )
;

-- ISSUE: OLD.scobs_id is still NULL thus the update does not get called

DROP RULE IF EXISTS fieldwork_upd_UOBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_upd_UOBS AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."UnitObservations"
 SET
  notes = NEW.unit_notes,
  alert = NEW.unit_alert,
  photo = NEW.unit_photo,
  chlorophytae_presence_unit = NEW.chlorophytae_presence_unit,
  coverage_rate_unit = NEW.coverage_rate_unit,
  emergents_unit = NEW.emergents_unit,
  float_nymphaeids_unit = NEW.float_nymphaeids_unit,
  float_pleustophytes_unit = NEW.float_pleustophytes_unit,
  chlorophytae_notes_unit = NEW.chlorophytae_notes_unit,
  organic_material = NEW.organic_material,
  dried_up = NEW.dried_up
WHERE
  unitobservation_id = OLD.unitobservation_id
  AND grts_address = OLD.grts_address
  AND visit_id = OLD.visit_id
;




DROP RULE IF EXISTS fieldwork_ins_POBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_ins_POBS AS
ON UPDATE TO "inbound"."FieldWork"
WHERE (NEW.perturbationobservation_id IS NULL
  AND NEW.link_observation_perturbation)
DO ALSO
 INSERT INTO "inbound"."PerturbationObservations" (
  teammember_id,
  date_visit,
  location,
  visit_id,
  is_linked_to_visit,
  grts_address,
  wkb_geometry,
  notes,
  alert,
  photo,
  other_perturbations,
  cow_pats,
  other_animal_manure,
  grazers,
  trampling,
  intense_livestock_farming,
  agriculture_nearby,
  recent_fertilization_nearby,
  busy_roads_nearby,
  industry_nearby,
  fish,
  birds,
  bird_droppings,
  beaver,
  invasive_species,
  bank_reinforcement,
  drainage_structures,
  fencing
 ) VALUES (
  NEW.teammember_id,
  NEW.datetime_visit::date,
  CAST( NEW.grts_address AS varchar),
  NEW.visit_id,
  TRUE,
  NEW.grts_address,
  NEW.wkb_geometry,
  NEW.perturbation_notes,
  NEW.perturbation_alert,
  NEW.perturbation_photo,
  NEW.other_perturbations,
  NEW.cow_pats,
  NEW.other_animal_manure,
  NEW.grazers,
  NEW.trampling,
  NEW.intense_livestock_farming,
  NEW.agriculture_nearby,
  NEW.recent_fertilization_nearby,
  NEW.busy_roads_nearby,
  NEW.industry_nearby,
  NEW.fish,
  NEW.birds,
  NEW.bird_droppings,
  NEW.beaver,
  NEW.invasive_species,
  NEW.bank_reinforcement,
  NEW.drainage_structures,
  NEW.fencing
 )
;


DROP RULE IF EXISTS fieldwork_upd_POBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_upd_POBS AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."PerturbationObservations"
 SET
  notes = NEW.perturbation_notes,
  alert = NEW.perturbation_alert,
  photo = NEW.perturbation_photo,
  other_perturbations = NEW.other_perturbations,
  cow_pats = NEW.cow_pats,
  other_animal_manure = NEW.other_animal_manure,
  grazers = NEW.grazers,
  trampling = NEW.trampling,
  intense_livestock_farming = NEW.intense_livestock_farming,
  agriculture_nearby = NEW.agriculture_nearby,
  recent_fertilization_nearby = NEW.recent_fertilization_nearby,
  busy_roads_nearby = NEW.busy_roads_nearby,
  industry_nearby = NEW.industry_nearby,
  fish = NEW.fish,
  birds = NEW.birds,
  bird_droppings = NEW.bird_droppings,
  beaver = NEW.beaver,
  invasive_species = NEW.invasive_species,
  bank_reinforcement = NEW.bank_reinforcement,
  drainage_structures = NEW.drainage_structures,
  fencing = NEW.fencing
WHERE
  perturbationobservation_id = OLD.perturbationobservation_id
  AND grts_address = OLD.grts_address
  AND visit_id = OLD.visit_id
;





DROP RULE IF EXISTS fieldwork_ins_MOBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_ins_MOBS AS
ON UPDATE TO "inbound"."FieldWork"
WHERE (NEW.meteorolobservation_id IS NULL
  AND NEW.link_observation_meteorology)
DO ALSO
 INSERT INTO "inbound"."MeteorolObservations" (
  teammember_id,
  date_visit,
  location,
  visit_id,
  is_linked_to_visit,
  grts_address,
  wkb_geometry,
  notes,
  alert,
  photo,
  exceptional,
  precipitation,
  precipitation_specify,
  precipitation_intensity
 ) VALUES (
  NEW.teammember_id,
  NEW.datetime_visit::date,
  CAST( NEW.grts_address AS varchar),
  NEW.visit_id,
  TRUE,
  NEW.grts_address,
  NEW.wkb_geometry,
  NEW.meteo_notes,
  NEW.meteo_alert,
  NEW.meteo_photo,
  NEW.exceptional,
  NEW.precipitation,
  NEW.precipitation_specify,
  NEW.precipitation_intensity
 )
;


DROP RULE IF EXISTS fieldwork_upd_MOBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_upd_MOBS AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."MeteorolObservations"
 SET
  notes = NEW.meteo_notes,
  alert = NEW.meteo_alert,
  photo = NEW.meteo_photo,
  exceptional = NEW.exceptional,
  precipitation = NEW.precipitation,
  precipitation_specify = NEW.precipitation_specify,
  precipitation_intensity = NEW.precipitation_intensity,
  overcast = NEW.overcast,
  wind = NEW.wind
WHERE
  meteorolobservation_id = OLD.meteorolobservation_id
  AND grts_address = OLD.grts_address
  AND visit_id = OLD.visit_id
;




GRANT SELECT ON  "inbound"."FieldWork"  TO  viewer_mnmdb;
GRANT UPDATE ON  "inbound"."FieldWork"  TO  user_surfdb;



-- DROP VIEW IF EXISTS  "inbound"."MyFieldWork" ;
CREATE OR REPLACE VIEW "inbound"."MyFieldWork" AS
SELECT * FROM "inbound"."FieldWork"
WHERE teammember_assigned IN (
  SELECT DISTINCT teammember_id
  FROM "metadata"."TeamMembers"
  WHERE (username = 'all_surfers')
    OR (LOWER(username) = LOWER(current_user))
) OR visit_done;



GRANT SELECT ON  "inbound"."MyFieldWork"  TO  viewer_mnmdb;
GRANT UPDATE ON  "inbound"."MyFieldWork"  TO  user_surfdb;


ABORT; -- deployed 20261215

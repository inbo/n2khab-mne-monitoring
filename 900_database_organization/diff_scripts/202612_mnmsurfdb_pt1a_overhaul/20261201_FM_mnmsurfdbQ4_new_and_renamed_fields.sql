BEGIN;

-- "inbound"."Visits".show_vegetation_period_forms
ALTER TABLE "inbound"."Visits" ADD COLUMN show_vegetation_period_forms boolean NOT NULL DEFAULT FALSE;
COMMENT ON COLUMN "inbound"."Visits".show_vegetation_period_forms IS E'hide or show extra form fields for vegetation period, determined (1) by date, (2) by MV, (3) ad hoc in the field';




-- "inbound"."LenticVisits".chlorophytae_presence_sp <- chlorophytae_presence,
ALTER TABLE "inbound"."LenticVisits" RENAME COLUMN chlorophytae_presence TO chlorophytae_presence_sp;
COMMENT ON COLUMN "inbound"."LenticVisits".chlorophytae_presence_sp IS E'presence of vegetation, metaphyton and/or float at the sample point';


-- "inbound"."LenticVisits".coverage_rate_sp,
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN coverage_rate_sp integer CHECK (coverage_rate_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".coverage_rate_sp IS E'coverage rate at sampling point';


-- "inbound"."LenticVisits".submerged_pvi_sp,
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN submerged_pvi_sp integer CHECK (submerged_pvi_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".submerged_pvi_sp IS E'submerged vegetation, Percentage of Volume Inhabited';


-- "inbound"."LenticVisits".emergents_sp,
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN emergents_sp integer CHECK (emergents_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".emergents_sp IS E'emergent vegetation (percent coverage)';


-- "inbound"."LenticVisits".float_nymphaeids_sp,
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN float_nymphaeids_sp integer CHECK (float_nymphaeids_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".float_nymphaeids_sp IS E'nymphaeids (rooted floating plants, percent coverage)';


-- "inbound"."LenticVisits".float_pleustophytes_sp,
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN float_pleustophytes_sp integer CHECK (float_pleustophytes_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".float_pleustophytes_sp IS E'pleustophytes (free-floating plants, percent coverage)';


-- "inbound"."LenticVisits".metaphyton_sp,
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN metaphyton_sp integer CHECK (metaphyton_sp >= 0);
COMMENT ON COLUMN "inbound"."LenticVisits".metaphyton_sp IS E'metaphyton (metaphytic filamentous algae, percent coverage)';


-- "inbound"."LenticVisits".chlorophytae_notes_sp <- chlorophytae_specification,
ALTER TABLE "inbound"."LenticVisits" RENAME COLUMN chlorophytae_specification TO chlorophytae_notes_sp;
COMMENT ON COLUMN "inbound"."LenticVisits".chlorophytae_notes_sp IS E'specification of non-open water and expected effect on sample';

-- "inbound"."LenticVisits".float_layer
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN float_layer varchar;
COMMENT ON COLUMN "inbound"."LenticVisits".float_layer IS E'floating layer of proximity (2m) of sampling point';


-- "inbound"."LenticVisits".issue_waterlevel_accuracy
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN issue_waterlevel_accuracy boolean NOT NULL DEFAULT FALSE;
COMMENT ON COLUMN "inbound"."LenticVisits".issue_waterlevel_accuracy IS E'indicate problems with the accuracy of RTK waterlevel measurements';


-- "inbound"."LenticVisits".ice_layer_is_present
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN ice_layer_is_present boolean NOT NULL DEFAULT FALSE;
COMMENT ON COLUMN "inbound"."LenticVisits".ice_layer_is_present IS E'flag occasions where an ice layer was encountered';


-- "inbound"."LenticVisits".noteworthy_color_or_smell
ALTER TABLE "inbound"."LenticVisits" ADD COLUMN noteworthy_color_or_smell varchar;
COMMENT ON COLUMN "inbound"."LenticVisits".noteworthy_color_or_smell IS E'remarkably good or bad color, smell, or taste of the water';



-- "inbound"."SampleContextObservations".chlorophytae_presence_unit,
ALTER TABLE "inbound"."SampleContextObservations" ADD COLUMN chlorophytae_presence_unit boolean;
COMMENT ON COLUMN "inbound"."SampleContextObservations".chlorophytae_presence_unit IS E'presence of vegetation, metaphyton and/or float at the sample point';

-- "inbound"."SampleContextObservations".coverage_rate_unit,
ALTER TABLE "inbound"."SampleContextObservations" RENAME COLUMN coverage_rate TO coverage_rate_unit;
ALTER TABLE "inbound"."SampleContextObservations" ADD CONSTRAINT "SampleContextObservations_coverage_rate_unit_check" CHECK (coverage_rate_unit >= 0);
COMMENT ON COLUMN "inbound"."SampleContextObservations".coverage_rate_unit IS E'coverage / rate of non-open water, in percent';

-- "inbound"."SampleContextObservations".emergents_unit,
ALTER TABLE "inbound"."SampleContextObservations" RENAME COLUMN emergents TO emergents_unit;
ALTER TABLE "inbound"."SampleContextObservations" ADD CONSTRAINT "SampleContextObservations_emergents_unit_check" CHECK (emergents_unit >= 0);
COMMENT ON COLUMN "inbound"."SampleContextObservations".emergents_unit IS E'horizontal projection of ground-rooted plants which emerge from the water surface';

-- "inbound"."SampleContextObservations".float_nymphaeids_unit,
ALTER TABLE "inbound"."SampleContextObservations" RENAME COLUMN float_nymphaeids TO float_nymphaeids_unit;
ALTER TABLE "inbound"."SampleContextObservations" ADD CONSTRAINT "SampleContextObservations_float_nymphaeids_unit_check" CHECK (float_nymphaeids_unit >= 0);
COMMENT ON COLUMN "inbound"."SampleContextObservations".float_nymphaeids_unit IS E'coverage rate with floating parts of rooted plants (Nymphaeaceae, e.g. Nymphaea, Nuphar); horizontal surface / percent';

-- "inbound"."SampleContextObservations".float_pleustophytes_unit,
ALTER TABLE "inbound"."SampleContextObservations" RENAME COLUMN float_pleustophytes TO float_pleustophytes_unit;
ALTER TABLE "inbound"."SampleContextObservations" ADD CONSTRAINT "SampleContextObservations_float_pleustophytes_unit_check" CHECK (float_pleustophytes_unit >= 0);
COMMENT ON COLUMN "inbound"."SampleContextObservations".float_pleustophytes_unit IS E'coverage rate with floating plants (e.g. Lemnoidae, Stratiotes); horizontal surface / percent';

-- "inbound"."SampleContextObservations".metaphyton_unit,
ALTER TABLE "inbound"."SampleContextObservations" RENAME COLUMN metaphyton TO metaphyton_unit;
ALTER TABLE "inbound"."SampleContextObservations" ADD CONSTRAINT "SampleContextObservations_metaphyton_unit_check" CHECK (metaphyton_unit >= 0);
COMMENT ON COLUMN "inbound"."SampleContextObservations".metaphyton_unit IS E'water column coverage rate (percentage) of metaphytic filamentous algae';

-- "inbound"."SampleContextObservations".chlorophytae_notes_unit,
ALTER TABLE "inbound"."SampleContextObservations" ADD COLUMN chlorophytae_notes_unit varchar;
COMMENT ON COLUMN "inbound"."SampleContextObservations".chlorophytae_notes_unit IS E'specification of chlorophyll-bearers water and expected effect on sample';

-- "inbound"."SampleContextObservations".hemispheric_photo,
ALTER TABLE "inbound"."SampleContextObservations" ADD COLUMN hemispheric_photo varchar;
COMMENT ON COLUMN "inbound"."SampleContextObservations".hemispheric_photo IS E'hemispheric photo to estimate aerial situation of the sample unit';


-- All below is the re-creation of the FieldWork and FieldworkPlanning views.
-- Those are identical to the respective view SQL sheets.

DROP VIEW IF EXISTS "inbound"."FieldWork" CASCADE;
CREATE VIEW "inbound"."FieldWork" AS
SELECT
  LOC.*,
  VISIT.stratums,
  VISIT.stratums AS stratum,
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
  INFO.recovery_hints,
  INFO.equipment_recommendations,
  INFO.is_secret_location,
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
    VISIT.issue_waterlevel_accuracy,
    VISIT.ice_layer_is_present,
  VISIT.sample_notes,
  VISIT.project_code,
  VISIT.recipient_code,
  VISIT.sample_contamination,
  VISIT.sample_contamination_reason,
  VISIT.sneller_cm,
    VISIT.noteworthy_color_or_smell,
  VISIT.xphoto_sample,
  VISIT.meandering,
  VISIT.flowvel,
  VISIT.flowvel_method,
  VISIT.barriers,
  VISIT.current_pits,
  VISIT.link_observation_samplecontext,
  SCOBS.samplecontextobservation_id,
  SCOBS.notes AS samplecontext_notes,
  SCOBS.alert AS samplecontext_alert,
  SCOBS.photo AS samplecontext_photo,
    SCOBS.chlorophytae_presence_unit,
    SCOBS.coverage_rate_unit,
    SCOBS.emergents_unit,
    SCOBS.float_nymphaeids_unit,
    SCOBS.float_pleustophytes_unit,
    SCOBS.metaphyton_unit,
    SCOBS.chlorophytae_notes_unit,
  SCOBS.organic_material,
  SCOBS.shading,
    SCOBS.hemispheric_photo,
  VISIT.link_observation_perturbation,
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
  VISIT.link_observation_meteorology,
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
    VISIT.watertemperature_celsius,
    VISIT.sample_ph,
    VISIT.electric_conductivity_mus_cm,
    VISIT.dissolved_oxygen_mg_l,
    VISIT.dissolved_oxygen_percent,
    VISIT.color,
    VISIT.smell,
    VISIT.zooplankton,
    VISIT.macroinvertebrates,
    SCOBS.max_depth_cm,
    SCOBS.connectivity,
    SCOBS.seep_influence,
    SCOBS.leaf_deposition,
    SCOBS.submers_coverage,
    SCOBS.submers_pvi,
    MOBS.prior_48h,
    MOBS.airtemperature_celsius,
  MOBS.ice_layer_cm,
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
    ACT.activity_group ||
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
LEFT JOIN "inbound"."SampleContextObservations" AS SCOBS
  ON (LOC.grts_address = SCOBS.grts_address
  AND VISIT.date_visit = SCOBS.date_visit)
LEFT JOIN "inbound"."PerturbationObservations" AS POBS
  ON (LOC.grts_address = POBS.grts_address
  AND VISIT.date_visit = POBS.date_visit)
LEFT JOIN "inbound"."MeteorolObservations" AS MOBS
  ON (LOC.grts_address = MOBS.grts_address
  AND VISIT.date_visit = MOBS.date_visit)
WHERE TRUE
  AND (VISIT.date_visit_planned IS NOT NULL)
  AND (CAL.done_planning)
  AND ((CAL.excluded IS NULL) OR (NOT CAL.excluded))
  AND (ACT.activity_group IS NOT NULL)
  AND (VISIT.visit_done OR (CAL.fcal_not_archived))
  AND (VISIT.visit_done OR (VISIT.archive_version_id IS NULL))
;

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
  notes = NEW.notes,
  photo = NEW.photo,
  issues = NEW.issues,
  sampling_done = NEW.sampling_done,
  visit_done = NEW.visit_done,
  link_observation_samplecontext = NEW.link_observation_samplecontext,
  link_observation_meteorology = NEW.link_observation_meteorology,
  link_observation_perturbation = NEW.link_observation_perturbation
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
    issue_waterlevel_accuracy = NEW.issue_waterlevel_accuracy,
    ice_layer_is_present = NEW.ice_layer_is_present,
  sample_notes = NEW.sample_notes,
  project_code = NEW.project_code,
  recipient_code = NEW.recipient_code,
  sample_contamination = NEW.sample_contamination,
  sample_contamination_reason = NEW.sample_contamination_reason,
  sneller_cm = NEW.sneller_cm,
  noteworthy_color_or_smell = NEW.noteworthy_color_or_smell,
    xphoto_sample = NEW.xphoto_sample
 WHERE lenticvisit_id = OLD.lenticvisit_id
   AND visit_id = OLD.visit_id
   AND lenticvisit_id IS NOT NULL
;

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
  recovery_hints = NEW.recovery_hints,
  equipment_recommendations = NEW.equipment_recommendations,
  is_secret_location = NEW.is_secret_location
 WHERE locationinfo_id = OLD.locationinfo_id
;

DROP RULE IF EXISTS fieldwork_ins_SCOBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_ins_SCOBS AS
ON UPDATE TO "inbound"."FieldWork"
WHERE (NEW.samplecontextobservation_id IS NULL
  AND NEW.link_observation_samplecontext)
DO ALSO
 INSERT INTO "inbound"."SampleContextObservations" (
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
  metaphyton_unit,
    chlorophytae_notes_unit,
  organic_material,
  shading,
    hemispheric_photo
 ) VALUES (
  NEW.teammember_id,
  NEW.datetime_visit::date,
  CAST( NEW.grts_address AS varchar),
  NEW.grts_address,
  TRUE,
  NEW.visit_id,
  NEW.wkb_geometry,
  NEW.samplecontext_notes,
  NEW.samplecontext_alert,
  NEW.samplecontext_photo,
    NEW.chlorophytae_presence_unit,
   NEW.coverage_rate_unit,
   NEW.emergents_unit,
   NEW.float_nymphaeids_unit,
   NEW.float_pleustophytes_unit,
   NEW.metaphyton_unit,
    NEW.chlorophytae_notes_unit,
  NEW.organic_material,
  NEW.shading,
    NEW.hemispheric_photo
 )
;

DROP RULE IF EXISTS fieldwork_upd_SCOBS ON "inbound"."FieldWork";
CREATE RULE fieldwork_upd_SCOBS AS
ON UPDATE TO "inbound"."FieldWork"
DO ALSO
 UPDATE "inbound"."SampleContextObservations"
 SET
  notes = NEW.samplecontext_notes,
  alert = NEW.samplecontext_alert,
  photo = NEW.samplecontext_photo,
  chlorophytae_presence_unit = NEW.chlorophytae_presence_unit,
  coverage_rate_unit = NEW.coverage_rate_unit,
  emergents_unit = NEW.emergents_unit,
  float_nymphaeids_unit = NEW.float_nymphaeids_unit,
  float_pleustophytes_unit = NEW.float_pleustophytes_unit,
  metaphyton_unit = NEW.metaphyton_unit,
  chlorophytae_notes_unit = NEW.chlorophytae_notes_unit,
  organic_material = NEW.organic_material,
  shading = NEW.shading,
  hemispheric_photo = NEW.hemispheric_photo
WHERE
  samplecontextobservation_id = OLD.samplecontextobservation_id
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
  prior_48h,
  exceptional,
  precipitation,
  precipitation_specify,
  precipitation_intensity,
  overcast,
  airtemperature_celsius,
  wind,
  ice_layer_cm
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
  NEW.prior_48h,
  NEW.exceptional,
  NEW.precipitation,
  NEW.precipitation_specify,
  NEW.precipitation_intensity,
  NEW.overcast,
  NEW.airtemperature_celsius,
  NEW.wind,
  NEW.ice_layer_cm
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



DROP VIEW IF EXISTS  "outbound"."FieldworkPlanning" CASCADE;
CREATE OR REPLACE VIEW "outbound"."FieldworkPlanning" AS
SELECT
  LOC.*,
  UNIT.sampleunit_id,
  UNIT.stratum,
  UNIT.scheme_ps_targetpanels_served AS scheme_ps_targetpanels,
  UNIT.schemes,
  UNIT.domain_part,
  UNIT.is_forest,
  UNIT.in_mhq_samples,
  UNIT.has_mhq_assessment,
  INFO.locationinfo_id,
  INFO.accessibility_inaccessible,
  INFO.accessibility_revisit,
  INFO.permission_notes,
  INFO.landowner,
  INFO.recovery_hints,
  INFO.equipment_recommendations,
  INFO.is_secret_location,
  CAL.fieldcalendar_id,
  CAL.activity_group_id,
  ACT.activity_group,
  ACT.activity_group LIKE '%LENT%' AS is_lentic,
  ACT.activity_group LIKE '%LOT%' AS is_lotic,
  ACT.default_protocol_id,
  CAL.activity_rank,
  CAL.date_start,
  CAL.date_end,
  CAL.date_interval,
  CAL.date_end - current_date AS days_to_deadline,
  CAL.priority,
  CAL.matching_occasion,
  CAL.date_suggested,
  CAL.wait_any AS is_waiting,
  CAL.wait_watersurface,
  CAL.wait_3260,
  CAL.wait_7220,
  CAL.wait_floating,
  CAL.wait_obsolete_types,
  CAL.is_sideloaded,
  CAL.is_frozen,
  CAL.excluded,
  CAL.excluded_reason,
  CAL.done_planning,
  CAL.visit_id,
  VISIT.teammember_assigned,
  VISIT.date_visit_planned,
  VISIT.preparation_notes,
  VISIT.show_vegetation_period_forms,
  VISIT.date_visit,
  VISIT.photo,
  VISIT.protocol_id,
  VISIT.visit_done,
  LOCEVAL.loceval_type_assessed,
  LOCEVAL.loceval_positive,
  LOCEVAL.loceval_latest_date,
  LOCEVAL.loceval_colleague,
  LOCEVAL.loceval_photo,
  LOCEVAL.loceval_notes,
  CASE WHEN
    (CAL.is_frozen IS TRUE)
    OR (CAL.wait_any IS TRUE)
    OR (CAL.excluded IS TRUE)
    THEN 'noplan'
    ELSE
      CASE WHEN
        (CAL.done_planning IS FALSE)
      THEN 'todo'
      ELSE
        CASE WHEN
          (VISIT.visit_done IS TRUE)
        THEN 'visited'
        ELSE 'done'
        END
      END
    END AS status,
  CASE WHEN CAL.done_planning
      THEN '[✓] '
      ELSE '[_] '
      END ||
    SUBSTRING(ACT.activity_group from 5 for 4)  || ' ' ||
    CASE WHEN
      (CAL.priority IS NULL)
      THEN '(/) '
      ELSE '(' || CAL.priority::VARCHAR || ') '
      END ||
    TO_CHAR(CAL.date_start, 'yyyy-mm-dd') || ', ' ||
    CAL.stratum || ')'
  AS label
FROM "outbound"."FieldCalendars" AS CAL
LEFT JOIN "inbound"."Visits" AS VISIT
  ON CAL.visit_id = VISIT.visit_id
LEFT JOIN "outbound"."SampleUnits" AS UNIT
  ON UNIT.sampleunit_id = CAL.sampleunit_id
LEFT JOIN "metadata"."Locations" AS LOC
  ON LOC.location_id = UNIT.location_id
LEFT JOIN "outbound"."LocationInfos" AS INFO
  ON LOC.location_id = INFO.location_id
LEFT JOIN (
 SELECT
    activity_group_id,
    activity_group,
    is_surf_activity,
    protocol_id AS default_protocol_id
   FROM "metadata"."ActivityGroups"
   WHERE archive_version_id IS NULL
     AND is_surf_activity
 ) AS ACT
   ON ACT.activity_group_id = CAL.activity_group_id
LEFT JOIN (
  SELECT
    LJ.loceval_latest_date,
    LJ.grts_address,
    LE.type,
    LE.loceval_type_assessed,
    STRAT.stratum,
    LJ.loceval_replacement,
    LE.loceval_positive,
    LE.loceval_colleague,
    LE.loceval_photo,
    LE.loceval_notes
  FROM (
    SELECT DISTINCT
      location_id,
      grts_address,
      UNNEST(ARRAY(SELECT TRIM(UNNEST(STRING_TO_ARRAY(type_subset, ','))))) AS type,
      date AS loceval_latest_date,
      loceval_replacement,
      loceval_type_absence
    FROM "outbound"."LocationJournals"
    WHERE TRUE
      AND category IN ('biot', 'loceval')
      AND is_latest
  ) AS LJ
  LEFT JOIN (
    SELECT
      grts_address,
      type,
      type_assessed AS loceval_type_assessed,
      eval_date,
      eval_name AS loceval_colleague,
      (  ((LEVA.type_assessed IS NULL)
         OR (LEVA.type_assessed = LEVA.type))
         AND NOT LEVA.type_is_absent
      ) AS loceval_positive,
      photo AS loceval_photo,
      notes AS loceval_notes
    FROM "transfer"."LocationEvaluations" AS LEVA
    WHERE eval_source = 'loceval'
  ) AS LE
    ON (LE.grts_address = LJ.grts_address)
    AND (LE.type = LJ.type)
    -- AND (LJ.loceval_latest_date = LE.eval_date)
  LEFT JOIN (
    SELECT DISTINCT type, stratum
    FROM "metadata"."N2kHabStrata"
    GROUP BY type, stratum
  ) AS STRAT
  ON LE.type = STRAT.type -- note that this duplicates rows
  WHERE TRUE
    AND LE.grts_address IS NOT NULL
) AS LOCEVAL
  ON UNIT.grts_address = LOCEVAL.grts_address
  AND UNIT.stratum = LOCEVAL.stratum
WHERE TRUE
  AND (ACT.activity_group IS NOT NULL)
  AND (UNIT.archive_version_id IS NULL)
  AND (CAL.archive_version_id IS NULL)
ORDER BY
  CAL.date_end,
  CAL.priority,
  is_waiting,
  UNIT.stratum,
  UNIT.grts_address,
  CAL.activity_rank,
  CAL.activity_group_id
;

-- SELECT DISTINCT visit_done, count(*) FROM "inbound"."Visits" GROUP BY visit_done;
--  AND LOC.grts_address = 48578229

DROP RULE IF EXISTS FieldworkPlanning_upd0 ON "outbound"."FieldworkPlanning";
CREATE RULE FieldworkPlanning_upd0 AS
ON UPDATE TO "outbound"."FieldworkPlanning"
DO INSTEAD NOTHING;

DROP RULE IF EXISTS FieldworkPlanning_upd1 ON "outbound"."FieldworkPlanning";
DROP RULE IF EXISTS FieldworkPlanning_upd_CAL ON "outbound"."FieldworkPlanning";
CREATE RULE FieldworkPlanning_upd_CAL AS
ON UPDATE TO "outbound"."FieldworkPlanning"
DO ALSO
 UPDATE "outbound"."FieldCalendars"
 SET
  excluded = NEW.excluded,
  excluded_reason = NEW.excluded_reason,
  done_planning = NEW.done_planning
 WHERE fieldcalendar_id = OLD.fieldcalendar_id
;

DROP RULE IF EXISTS FieldworkPlanning_upd_VISITs ON "outbound"."FieldworkPlanning";
CREATE RULE FieldworkPlanning_upd_VISITs AS
ON UPDATE TO "outbound"."FieldworkPlanning"
DO ALSO
 UPDATE "inbound"."Visits"
 SET
  teammember_assigned = NEW.teammember_assigned,
  date_visit_planned = NEW.date_visit_planned,
  preparation_notes = NEW.preparation_notes,
  show_vegetation_period_forms = NEW.show_vegetation_period_forms
 WHERE visit_id = OLD.visit_id
;


DROP RULE IF EXISTS FieldworkPlanning_upd2 ON "outbound"."FieldworkPlanning";
DROP RULE IF EXISTS FieldworkPlanning_upd_INFOs ON "outbound"."FieldworkPlanning";
CREATE RULE FieldworkPlanning_upd_INFOs AS
ON UPDATE TO "outbound"."FieldworkPlanning"
DO ALSO
 UPDATE "outbound"."LocationInfos"
 SET
  permission_notes = NEW.permission_notes,
  equipment_recommendations = NEW.equipment_recommendations,
  is_secret_location = NEW.is_secret_location
 WHERE locationinfo_id = OLD.locationinfo_id
;

GRANT SELECT ON  "outbound"."FieldworkPlanning"  TO  viewer_mnmdb;
GRANT UPDATE ON  "outbound"."FieldworkPlanning"  TO  planner_surfdb;


ABORT; -- deployed 20261215

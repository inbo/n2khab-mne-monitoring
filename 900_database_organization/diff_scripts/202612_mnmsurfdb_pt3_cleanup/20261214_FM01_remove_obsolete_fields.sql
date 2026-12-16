BEGIN;


DROP VIEW IF EXISTS "inbound"."FieldWork" CASCADE;
DROP VIEW IF EXISTS "inbound"."AllVisits" CASCADE;
DROP VIEW IF EXISTS "inbound"."SampleContextObservations" CASCADE;

ALTER TABLE "inbound"."LenticVisits" DROP COLUMN watertemperature_celsius;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN sample_ph;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN electric_conductivity_mus_cm;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN dissolved_oxygen_mg_l;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN dissolved_oxygen_percent;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN color;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN smell;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN zooplankton;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN macroinvertebrates;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN IF EXISTS phytoplankton;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN IF EXISTS ice_layer_cm;
ALTER TABLE "inbound"."LenticVisits" DROP COLUMN IF EXISTS latest_calibration;



ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS waterdepth_samplingpoint_m;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS ice_layer_cm;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS vegetation_and_algae;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS color;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS smell;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS sample_ph;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS watertemperature_celsius;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS electric_conductivity_mus_cm;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS dissolved_oxygen_mg_l;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS dissolved_oxygen_percent;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS turbidity;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS latest_calibration;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS phytoplankton;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS zooplankton;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS macroinvertebrates;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS open_water;
ALTER TABLE "inbound"."LoticVisits" DROP COLUMN IF EXISTS water_clarity;

ALTER TABLE "inbound"."LoticVisits" ADD COLUMN chlorophytae_presence_sp boolean;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN coverage_rate_sp integer CHECK (coverage_rate_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN submerged_coverage_sp integer CHECK (submerged_coverage_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN submerged_pvi_sp integer CHECK (submerged_pvi_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN emergents_sp integer CHECK (emergents_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN float_nymphaeids_sp integer CHECK (float_nymphaeids_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN float_pleustophytes_sp integer CHECK (float_pleustophytes_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN metaphyton_sp integer CHECK (metaphyton_sp >= 0);
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN chlorophytae_notes_sp varchar;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN waterlevel_elevation_mtaw double precision;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN shading integer;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN hemispheric_photo varchar;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN issue_waterlevel_accuracy boolean NOT NULL DEFAULT FALSE;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN ice_layer_is_present boolean NOT NULL DEFAULT FALSE;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN sample_contamination boolean NOT NULL DEFAULT FALSE;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN sample_contamination_reason varchar;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN noteworthy_color_or_smell varchar;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN other_plankton varchar;
ALTER TABLE "inbound"."LoticVisits" ADD COLUMN xphoto_sample varchar;


COMMENT ON TABLE "inbound"."LoticVisits" IS E'field data collected for lotic habitat types (streams etc); subset of Visits';
COMMENT ON COLUMN "inbound"."LoticVisits".loticvisit_id IS E'technical index (extra, on top of visit_id)';
COMMENT ON COLUMN "inbound"."LoticVisits".equipment IS E'(wadend, schepstok) - sampling equipment (wading, scoop stick)';
COMMENT ON COLUMN "inbound"."LoticVisits".chlorophytae_presence_sp IS E'presence of vegetation, metaphyton and/or float at the sample point';
COMMENT ON COLUMN "inbound"."LoticVisits".coverage_rate_sp IS E'coverage rate at sampling point';
COMMENT ON COLUMN "inbound"."LoticVisits".submerged_coverage_sp IS E'coverage with submersive plants';
COMMENT ON COLUMN "inbound"."LoticVisits".submerged_pvi_sp IS E'submerged vegetation, Percentage of Volume Inhabited';
COMMENT ON COLUMN "inbound"."LoticVisits".emergents_sp IS E'emergent vegetation (percent coverage)';
COMMENT ON COLUMN "inbound"."LoticVisits".float_nymphaeids_sp IS E'nymphaeids (rooted floating plants, percent coverage)';
COMMENT ON COLUMN "inbound"."LoticVisits".float_pleustophytes_sp IS E'pleustophytes (free-floating plants, percent coverage)';
COMMENT ON COLUMN "inbound"."LoticVisits".metaphyton_sp IS E'metaphyton (metaphytic filamentous algae, percent coverage)';
COMMENT ON COLUMN "inbound"."LoticVisits".chlorophytae_notes_sp IS E'specification of non-open water and expected effect on sample';
COMMENT ON COLUMN "inbound"."LoticVisits".float_layer IS E'floating layer of proximity (2m) of sampling point';
COMMENT ON COLUMN "inbound"."LoticVisits".waterdepth_samplingpoint_cm IS E'the current depth of the water body at the sampling point';
COMMENT ON COLUMN "inbound"."LoticVisits".secchi_depth_cm IS E'the depth at which a monochrome radially patterned disc is visually perceivable, with the tools of Angelo Secchi (1865)';
COMMENT ON COLUMN "inbound"."LoticVisits".clear_to_bottom IS E'all clear: whether Secchi depth equals water depth at sampling point';
COMMENT ON COLUMN "inbound"."LoticVisits".sludge_thickness IS E'sludge layer thickness in centimeters';
COMMENT ON COLUMN "inbound"."LoticVisits".waterlevel_elevation_mtaw IS E'elevation of the water level (mTAW)';
COMMENT ON COLUMN "inbound"."LoticVisits".shading IS E'percantage shading of the water surface (estimated, noon)';
COMMENT ON COLUMN "inbound"."LoticVisits".hemispheric_photo IS E'hemispheric photo to estimate aerial situation of the sample unit';
COMMENT ON COLUMN "inbound"."LoticVisits".issue_waterlevel_accuracy IS E'indicate problems with the accuracy of RTK waterlevel measurements';
COMMENT ON COLUMN "inbound"."LoticVisits".ice_layer_is_present IS E'flag occasions where an ice layer was encountered';
COMMENT ON COLUMN "inbound"."LoticVisits".sample_notes IS E'misc notes on hydrological parameters';
COMMENT ON COLUMN "inbound"."LoticVisits".project_code IS E'LIMS project code of this sample';
COMMENT ON COLUMN "inbound"."LoticVisits".recipient_code IS E'LIMS recipient code of this sample';
COMMENT ON COLUMN "inbound"."LoticVisits".sample_contamination IS E'(waar/onwaar) - whether the sample is contaminated, i.e. not free of dirt particles';
COMMENT ON COLUMN "inbound"."LoticVisits".sample_contamination_reason IS E'reason / character of the sample contamination';
COMMENT ON COLUMN "inbound"."LoticVisits".noteworthy_color_or_smell IS E'remarkably good or bad color, smell, or taste of the water';
COMMENT ON COLUMN "inbound"."LoticVisits".other_plankton IS E'other floating stuff: zooplankton, macro-invertebrates, weird phytoplankton, whales';
COMMENT ON COLUMN "inbound"."LoticVisits".sneller_cm IS E'visibility depth of a small Secchi disc in a gray PVC tube filled with sample water';
COMMENT ON COLUMN "inbound"."LoticVisits".xphoto_sample IS E'extra photo of the sample water in a bucket';
COMMENT ON COLUMN "inbound"."LoticVisits".meandering IS E'meandering/micromeandering of a stream';
COMMENT ON COLUMN "inbound"."LoticVisits".flowvel IS E'flow velocity measured in m/s';
COMMENT ON COLUMN "inbound"."LoticVisits".flowvel_method IS E'flow velocity measurement method (e.g. the orange method™)';
COMMENT ON COLUMN "inbound"."LoticVisits".barriers IS E'pump, valve, unnatural mouth, base, pit, siphon, diver';
COMMENT ON COLUMN "inbound"."LoticVisits".current_pits IS E'tbd';


ALTER TABLE "inbound"."UnitObservations" DROP COLUMN shading;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN hemispheric_photo;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN max_depth_cm;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN connectivity;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN seep_influence;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN leaf_deposition;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN submers_coverage;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN submers_pvi;
ALTER TABLE "inbound"."UnitObservations" DROP COLUMN metaphyton_unit;

ALTER TABLE "inbound"."MeteorolObservations" DROP COLUMN "current";
ALTER TABLE "inbound"."MeteorolObservations" DROP COLUMN prior_48h;
ALTER TABLE "inbound"."MeteorolObservations" DROP COLUMN airtemperature_celsius;
ALTER TABLE "inbound"."MeteorolObservations" DROP COLUMN ice_layer_cm;


/* restore view */


-- CREATE VIEW "inbound"."FieldWork" AS
-- !! requires extra fields (next diff script)


CREATE VIEW "inbound"."AllVisits" AS
SELECT *
FROM ONLY "inbound"."Visits"
NATURAL FULL JOIN "inbound"."LenticVisits"
NATURAL FULL JOIN "inbound"."LoticVisits"
NATURAL FULL JOIN "inbound"."OtherVisits"
ORDER BY visit_id ASC
;


-- first, erase all default updating activities
CREATE RULE AllVisits_upd0 AS
ON UPDATE TO "inbound"."AllVisits"
DO INSTEAD NOTHING;


GRANT SELECT ON  "inbound"."AllVisits"  TO  viewer_mnmdb;


ABORT; -- deployed 20261215

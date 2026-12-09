---
aliases:
tags:
  - mnmsurfdb
  - FieldWork
  - Observations
  - qgis
  - qfield
started: 2026-12-07
finished:
execution:
status: false
priority: 10
---

[[overhaul mnmsurfdb field forms preparing 2027 Q1 campaign]]


## TODO Data Uniformity
There was a mix of using percentages and classes, which might be user-dependent.
e.g. 
```sql
SELECT DISTINCT log_user, shading FROM "inbound"."UnitObservations";
```

Those must be homogenized asap.


+ TODO sampling points
  + [ ] move data from "staalname effectief" (SamplingPoints) -> "staalname doelpunten" (TargetPoints)

+ TODO Protocol:
  + [ ] filter SPPs
  + [ ] add new ones and dummies
  + [ ] make sure default selection works

+ [ ] move data from `submers_coverage` and `submers_pvi` to `_sp` equivalents; consider copying over other fields

## Classes to Percentages

There was repeated and inconsistent communication by #FM and #NDT about how to fill a number of fields used to capture deviations from "open water" = **coverage by different types of aquatic vegetation** on aquatic sample units, as captured mostly in #UnitObservations but also affecting prior #LenticVisits.
The two options to fill those were:
+ as a class category (nl: "klasse")
+ as a continuous percentage of covered surface

After thorough evaluation, we now **converged to using percentages**.
Percentages can be sorted into meaningful categories *ex post* without loss of data.
However, limited accuracy of the field assessments is expected and absolutely acceptable (it is hard to estimate the percentage coverage visually when looking at larger units, except maybe for the most extreme percentages close to 0% or 100%).

Additionally, the assessment of vegetation composition for water area coverage has been duplicated:
+ Previously, we only assessed this in the tab for the Unit ("Poel"/"Plas"); however, it was not explicitly mentioned whether this only refers to the proximity of a sampling point (and for some measures, that is most certainly the case).
+ Going further, we will:
	1. visually determine *all* vegetation coverage parameters for an area of `2m` around the sampling point ( #LenticVisits ), and
	2. estimate a subset of the same parameters for the whole water surface, i.e. on level of the #UnitObservations.


The following list of fields is affected.
```sql
-- fields still in use for UnitObservations:
SELECT DISTINCT log_user, coverage_rate_unit FROM "inbound"."UnitObservations" ORDER BY log_user;
SELECT DISTINCT log_user, emergents_unit FROM "inbound"."UnitObservations"; ORDER BY log_user;
SELECT DISTINCT log_user, float_nymphaeids_unit FROM "inbound"."UnitObservations"; ORDER BY log_user;
SELECT DISTINCT log_user, float_pleustophytes_unit FROM "inbound"."UnitObservations"; ORDER BY log_user;

-- fields still hanging in UnitObservations, but moved to LenticVisits:
SELECT DISTINCT log_user, shading FROM "inbound"."UnitObservations"; ORDER BY log_user;
SELECT DISTINCT log_user, submers_coverage FROM "inbound"."UnitObservations"; ORDER BY log_user;
SELECT DISTINCT log_user, submers_pvi FROM "inbound"."UnitObservations"; ORDER BY log_user;
SELECT DISTINCT log_user, metaphyton_unit FROM "inbound"."UnitObservations"; ORDER BY log_user;

-- fields to be archived:
SELECT DISTINCT max_depth_cm FROM "inbound"."UnitObservations";
SELECT DISTINCT connectivity FROM "inbound"."UnitObservations";
SELECT DISTINCT seep_influence FROM "inbound"."UnitObservations";

-- specials
SELECT DISTINCT leaf_deposition FROM "inbound"."UnitObservations";
-- compare to organic_material
```

**Example** manipulations:

```sql

-- create translation from classes to percentages
CREATE TEMP TABLE class_to_percentage(klasse INT, percentage INT);
INSERT INTO class_to_percentage(klasse, percentage) VALUES 
(1, 0),
(2, 13),
(3, 38),
(4, 63),
(5, 87),
(6, 100)
;


-- class to percentage
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers"
WHERE teammember_id IN (17, 18)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET metaphyton_unit = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.metaphyton_unit = c2p.klasse
;


-- For some fields, move data to Visits
UPDATE "inbound"."LenticVisits" AS LVIS
SET submerged_pvi_sp = OBS.submers_pvi
FROM (
SELECT DISTINCT visit_id, submers_pvi FROM "inbound"."UnitObservations"
) AS OBS
WHERE OBS.visit_id = LVIS.visit_id
  AND OBS.visit_id IS NOT NULL
  AND OBS.submers_pvi IS NOT NULL
--  AND LVIS.submerged_pvi_sp IS NULL
;

-- custom adjustment
-- SELECT DISTINCT organic_material FROM "inbound"."UnitObservations";
UPDATE "inbound"."UnitObservations"
SET organic_material =
 (
 CASE WHEN organic_material IS NULL THEN '' ELSE organic_material || '; ' END
 || '[leaf depo: ' || leaf_deposition::varchar || ']'
)
WHERE leaf_deposition IS NOT NULL
  AND leaf_deposition > 0
  AND organic_material NOT LIKE '%leaf depo%'
;

```


## data in obsolete fields

A number of fields in #LenticVisits and #UnitObservations became obsolete or was moved.

The easiest strategy seems to be to archive these data before dropping the fields.

|LenticVisits| |
|---|---|
|watertemperature_celsius|archive|
|sample_ph|archive|
|electric_conductivity_mus_cm|archive|
|dissolved_oxygen_mg_l|archive|
|dissolved_oxygen_percent|archive|
|color|archive|
|smell|archive|
|zooplankton|archive|
|macroinvertebrates|archive|

|UnitObservations| |
|---|---|
|shading|archive|
|max_depth_cm|archive|
|connectivity|archive|
|seep_influence|archive|
|leaf_deposition|archive|
|submers_coverage|archive|
|submers_pvi|archive|
|metaphyton_unit|archive|
 
|MeteorolObservations| |
|---|---|
|current|NOTES|
|prior_48h|NOTES|
|airtemperature_celsius|NOTES|


Fields which are empty (never used / design fault) and can be dropped directly:

|UnitObservations| |
|---|---|
|hemispheric_photo|DROP|

|MeteorolObservations| |
|---|---|
|ice_layer_cm|DROP|

Some fields were removed [[structure/implement optional and intrinsic matching occasions in all databases|previously]], and only the structure sheets required adjustment:

|LenticVisits| |
|---|---|
|water_clarity| |
|turbidity| |
|open_water| |
|waterdepth_samplingpoint_m| |
|phytoplankton| |
|ice_layer_cm| |
|latest_calibration| |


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
### strategy
A number of fields in #LenticVisits, #UnitObservations and #MeteorolObservations became obsolete or were moved.

The easiest strategy seems to be to archive these data before dropping the fields.

### backup

A combined query to fetch all relevant entries for backup goes as follows:

```sql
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
;

```

- These are INSERTed to a new table: `"archive"."ObsoleteVisitFields2026Q4"` #ObsoleteVisitFields2026Q4
- ... and also dumped to a #backup file 
	- note that `n2khab-mne-monitoring/900_database_organization/backups` is on `.gitignore`, to allow users to individually link in any backup directory (e.g. `ln -sf /path/to/backups/mnm_db /path/to/n2khab-mne-monitoring/900_database_organization/backups`)
	- This particular table got saved as `backups/20261211_overhaul_mnmsurfdb_obsoletefields.csv`

### Append Free Text Notes

For the obsolete fields in #MeteorolObservations, it is highly unlikely that we will ever need to recover that information in the future. 
Very few rows are filled, except for air temperature.
Any future efforts to determine e.g. ambient temperature will batch query those info's from available sources.
However, an easy safety measure is to concatenate the weather reports to the free `notes` field in that specific #Observations table.

The concatenation is a rather complex operation if we want to ensure that repeated application does not recursively concatenate the notes field:
```sql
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
;
```

However, once this query is established, it can be used in a `WITH ...` predefinition input to an `UPDATE ... FROM ...` query.

### overview of fields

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

## Bug in database init script
During some of the adjustments, an error was introduced which crashed the `MNMDatabaseToolbox.py` script init via `701_init_mnmsurfdb.py` just before the end (when applying the #views).

```
ERROR:  operator does not exist: boolean = character varying
HINT:  No operator matches the given name and argument types. You might need to add explicit type casts.
```

That issue stemmed from the #FieldWork view definition:
```sql
  SELECT *
  FROM ONLY "inbound"."Visits"
  NATURAL FULL JOIN "inbound"."LenticVisits"
  NATURAL FULL JOIN "inbound"."LoticVisits"
---[...]
;
```

... more specifically, a discrepancy in the [[locations/structure sheets|structure sheets]].
The data type of `float_layer` in #LenticVisits had been adjusted, and on `-staging` and `-testing`, the same had been achieved via surgery scripts for #LoticVisits.
However, the structure sheet for the latter was not adjusted.
Thus, whenever attempting to recreate structure on the `-dev` mirror, data types for the homologous `float_layer` field were inconsistent, blocking the attempt to `NATURAL FULL JOIN` both tables.

This was corrected by simply adjusting the data type cell in the structure sheets, then re-downloading the file and converting it to `csv`.

> [!note] Status of #LoticVisits 
> As of [[timeline/2026-12-11|2026-12-11]], I have neglected the #LoticVisits table.
> The idea is that it contains the exact same fields as `LenticVisits`, except for the name of the id column and five extra fields which are specific for water streams.
> The table has not been filled with any data yet, and will be batch-overhauled once the lotic types become activated.


## Misc

+ [[timeline/2026-12-11|2026-12-11]] forgot to add field `crassula_was_here` to structure sheet -> rectified
+ attempt to more efficiently join #Observations to #Visits via `visit_id` failed due to wrong table alias -> corrected
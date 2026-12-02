---
aliases:
tags:
  - mnmsurfdb
  - FieldWork
  - Observations
  - qgis
  - qfield
started: 2026-11-26
finished:
execution:
status: false
priority: 10
---


The previously used field #forms #fieldforms for capturing #mnmsurfdb #FieldWork were rather extensive. 
This was by purposeful design, since they served a test phase in which we still had to identify relevant information.

Preparing an intense winter campaign, we overhauled these forms.
#NDT has previously collected feedback from all stakeholders, and suggested changes on [[timeline/2026-11-25|2026-11-25]].

# Implementation Steps

## broader cleanup

Some excess fields had become obsolete shortly after inauguration of this database. 
Those were removed on [[timeline/2026-11-26|2026-11-26]].

## Unused `*Observations` Tables

### background
#Observations were introduced [[timeline/2026-07-02|2026-07-02]].
Shortly after, they were re-organized to match fieldwork concepts and technical requirements.

The obsolete tables contain:
+ `GeoObservations` --> 2 entries of 202607
+ `TerraBioObservations` --> 1 entry
+ `AquaBioObservations` --> 2 entries 2 entries
+ `LanduseObservations` --> 0 entries --> drop directly

These remaining data points stem from [[timeline/2026-07-07|our very first field test]] and are almost not worth transferring to the current logic.

### backup
Main focus here is on creating a meaningful backup for later access, before dropping the origin tables.
Using [[sql_tricks/create table as|`CREATE TABLE ... AS`]]:

```sql
CREATE TABLE "archive"."ObsoleteObservations2026Q4"
AS SELECT *
  FROM "inbound"."GeoObservations" GEO
NATURAL FULL JOIN "inbound"."TerraBioObservations" TERRA
NATURAL FULL JOIN "inbound"."AquaBioObservations" AQUA
NATURAL FULL JOIN "inbound"."LanduseObservations" LAND
;
```

### data migration

Using simple spreadsheet investigation to find which fields actually contain data:
```sql
\COPY (
SELECT * FROM "archive"."ObsoleteObservations2026Q4"
) TO '/data/mnm_db_backups/20261127_obsolete_Observations.csv' With CSV DELIMITER ',' HEADER
;
```

+ `notes` and `photo` could be filled
+  `grts_address` and `is_linked_to_visit` should be corrected

Because these were only two locations,
I hand-edited the field forms in QGIS.


### Drop Tables

```sql
DROP TABLE IF EXISTS "inbound"."GeoObservations";
DROP TABLE IF EXISTS "inbound"."TerraBioObservations";
DROP TABLE IF EXISTS "inbound"."AquaBioObservations";
DROP TABLE IF EXISTS "inbound"."LanduseObservations";
```

## Create New Structural Elements
### task progression
... and rename the most urgent ones

> [!note] goal
> get all structure in place for finalizing field forms
> remove excess fields later

(careful prep and feedback with #NDT, see [[archive/overhaul mnmsurfdb field forms 2027Q1 changes chat documentation|chat protocols]]).


+ there is a text description of changes to the current forms
	+ "Veldformulier 2027" / google drive
	+ these refer to the QGIS forms, i.e. indirectly coupled to the database

Overhaul steps:
+ [x] preparations: rough cleanup in unaffected tables
+ [x] create a "diff": spreadsheet of existing/new fields, mark changes
+ [x] add novel fields / rename
+ [ ] (spotlight) rename #SampleContextObservations to #UnitObservations
	+ [x] rename table with `ALTER TABLE...`
	+ [x] rename pk column name
	+ [ ] explore all constraints with `\d+ "inbound"."SampleContextObservations"` and rename them
	+ [x] adjust views
	+ [x] adjust all scripts
	+ [x] create redirecting view
	+ [ ] check for QGIS layers which connect directly
+ [ ] adjust #mnmsurfdb #FieldWork view 
+ [ ] adjust QGIS
+ [ ] migrate data / continuity: cleanup and move existing data points
+ [ ] prune: remove excess fields


Further data migration:
+ [x] after first huge block of column creations (see above)
+ [ ] adjust QGIS and QField on `-staging`

+ [ ] [[issue xphoto_sample in mnmsurfdb LenticVisits was missing from update rules and never saved]]
+ [ ] move data from `submers_coverage` and `submers_pvi` to `_sp` equivalents; consider copying over other fields
+ [ ] move `perturbation` and `weather` to their own tabs --> more attention

### QGIS Adjustments


## Vegetation Class Dropdown - OBSOLETE

+ create table with dropdown categories
	+ `"metadata"."DropdownClasses"` #DropdownClasses
	+ insert data for vegetation class (stored directly in [[locations/structure sheets|structure sheets]])
+ access via view, to allow later decoupling of fields
	+ `"inbound"."VegetationCoverageDropdown"`

> [!note] OBSOLETE
> As discussed with #NDT we will switch to using percentages.
> Values are continuous, whereas classes lose information due to binning.
> Percentages might be harder to estimate in the field, but we acknowledge that there is an error margin.
>
> For the moment,  out of time constraint and anticipation, this table and view are retained for future exaptation.

## TODO Data Uniformity
There was a mix of using percentages and classes, which might be user-dependent.
e.g. 
```sql
SELECT DISTINCT log_user, shading FROM "inbound"."SampleContextObservations";
```

Those must be homogenized asap.

## chat protocols

[[archive/overhaul mnmsurfdb field forms 2027Q1 changes chat documentation]]
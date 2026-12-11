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
  - FM
status: false
priority: 10
---

This is part of an [[overhaul mnmsurfdb field forms preparing 2027 Q1 campaign]]

-------

## broader cleanup

Some excess fields had become obsolete shortly after inauguration of this database. 
Those were removed on [[timeline/2026-11-26|2026-11-26]].

-------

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
Note that the changes are already in place on `-production`, since editing was direct. (A new copy to `-staging` brought them there as well.)


### Drop Tables

Finally, with the data moved to other tables and a backup in place, these tables can be dropped:

```sql
DROP TABLE IF EXISTS "inbound"."GeoObservations";
DROP TABLE IF EXISTS "inbound"."TerraBioObservations";
DROP TABLE IF EXISTS "inbound"."AquaBioObservations";
DROP TABLE IF EXISTS "inbound"."LanduseObservations";
```


-------
## Create New Structural Elements
### task progression
... and rename the most urgent ones

> [!note] goal
> get all structure in place for testing and then finalizing field forms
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
	+ [x] explore all constraints with `\d+ "inbound"."SampleContextObservations"` and rename them
	+ [x] adjust views
	+ [x] adjust all scripts
	+ [x] create redirecting view
	+ [x] check for QGIS layers which connect directly
+ [x] change data type of `float_layer` to `boolean` --> checked that column was empty
+ [x] adjust #mnmsurfdb #FieldWork view 
+ [x] adjust QGIS


Further data migration:
+ [x] after first huge block of column creations (see above)
+ [x] adjust QGIS and QField on `-testing`
+ [ ] [[checkbox to flag watercrassula presence in aquatic units shared over all databases]]
+ [x] dropdown `weinig/matig/veel` for `organic_material`
+ [x] move `perturbation` and `weather` to their own tabs --> more attention

+ [ ] store style files

To follow up:
- [[issue xphoto_sample in mnmsurfdb LenticVisits was missing from update rules and never saved]]

### QGIS Adjustments

#OZM require a testing version for exploring all the changes.

We work on the #testing mirror.
+ Data is "dump-restore" moved from `-staging`  (where the latest changes live) to `-testing`
	+ ```sh
	  pg_dump -U <user> -h <host> -p <port> -d mnmsurfdb_staging -N tiger -N public -c >/tmp/mnmsurfdb_db_test.txt
      nvim /tmp/mnmsurfdb_db_test.txt # replace admin user to the testing admin
      psql -U yoda -h <host> -p <port> -d mnmsurfdb_testing -W </tmp/mnmsurfdb_db_test.txt
      ```

The QGIS layers must be redirected to the testing mirror in a COPY of the fieldwork project.
+ using a self-compiled version of the [outdated `changeDataSource` Plugin](https://plugins.qgis.org/plugins/changeDataSource/#plugin-versions)
+ adjust connection string of `SampleContextObservations` ( now #UnitObservations )
```qgis
dbname='mnmsurfdb_testing' host=<host> port=<port> authcfg=mnmuser key='unitobservation_id' srid=31370 type=Point checkPrimaryKeyUnicity='0' table="inbound"."UnitObservations" (wkb_geometry)
```
+ also adjust the project name in "Properties"
+ Planning Permissions: testers may plan field visits themselves
	+ `GRANT UPDATE ON "outbound"."FieldCalendars" TO  viewer_mnmdb;`
	+ `GRANT UPDATE ON  "outbound"."FieldworkPlanning"  TO  viewer_mnmdb;`
+ copy latest forms for `FieldworkPlanning` to the regular `FieldWork` project so that they can plan in-project
	+ adjust value relation columns to the right tables

Then work through the field forms and adjust them.
+ #FieldWork forms
+ Planning: add control for conditional season visibility
Finally, test for myself.

-------
## [[timeline/2026-12-04|2026-12-04]] Meeting *post-hoc* Adjustments

+ remove NOT NULL from "inbound"."Observations"."alert" -> would crash QGIS because `alert` not front up any more
	+ ```sql
	  ALTER TABLE "inbound"."Observations" ALTER COLUMN alert DROP NOT NULL;
	  ```
	  
+ live demo errors in QGIS were because no "teammember_id" was selected by user (me) -> set NOT NULL constraint in QGIS for visual cue.

+ Map layer "veldwerkplanning" can be used exceptionally to activate your own locations.
  + permissions were okay -> QGIS bug?
  + I had to re-create the "veldwerkplanning"; now editing it will work (on `testing` mirror).

+ `show_vegetation_period_forms`:
  + [X] rename to "lente-/zomeractiviteit"
  + [X] ensure summer visits are ON
    + ```sql
       UPDATE "inbound"."LenticVisits"
       SET show_vegetation_period_forms = TRUE
       WHERE date_start >= '2027-04-01'
       AND date_start < '2027-11-01'
       ;
      ```

+ Set geoid for "inmeten hoogte" / `ElevationPoints`
  + is now Oostend Height

+ specify that float layer is non-veggie
+ Chlorophytae @SP only visible in summer
+ remove "metaphyton @PLAS"
+ photos in Observations ("poel/verstoringen/weer") are now labeled "optioneel"

+ "shading" and "hemispheric photo"
  + moved to "LenticVisits" -> sampling tab
  + are now summer extras
  + "ijslaag" only shown in winter

+ additional fields
  + [x] Chlorophytae at sampling point // `LenticVisits.submerged_coverage`
  + [x] sample_contamination block in LenticVisits // `other_plankton`
  + [x] ++ shading
  + [x] ++ hemispheric_photo


-------
##  Enabling Drop-Down fields in #QField via #DropdownClasses

### General Considerations and Constraints for Handling of Dropdowns

> [!note] Necessity #mnmsurfdb 
> For work on surface water, many fields are supposed to be consistently filled with a given set of valid categories.
> Dropdowns are the ideal widget for these fields.
> 
> QGIS can theoretically handle dropdowns which are directly stored in the forms, i.e. by providing a list of valid options directly in #QGIS.
> However, according to my latest tests, those do not transfer to #QField.
>
> The only variant which *did* work for dropdowns are `Value Relation` form fields, which are thus used as a workaround.
> Value relation types require a lookup table present somewhere in the project.


create table with dropdown categories
+ `"metadata"."DropdownClasses"` #DropdownClasses
+ access via views, to allow later decoupling of fields
+ data stored alongside table definition in [[structure sheets]]

To discuss: whether and how these are stored in tables.
+ option 1: one table per dropdown --> potentially leads to many small scattered tables which inflate the structure sheets.
+ option 2 (currently preferred by #FM): one general table with all dropdown categories; views which filter these per field.

Option 2 was implemented under the time pressure of this present feature dev; strategy might well be changed later in favor of individual tables.

### Vegetation Class Dropdown - OBSOLETE

based on #DropdownClasses 
+ insert data for vegetation class (stored directly in [[locations/structure sheets|structure sheets]])
+ `"inbound"."VegetationCoverageDropdown"`

> [!note] OBSOLETE
> As discussed with #NDT we will switch to using percentages.
> Values are continuous, whereas classes lose information due to binning.
> Percentages might be harder to estimate in the field, but we acknowledge that there is an error margin.
>
> For the moment,  out of time constraint and anticipation, this table and view are retained for future exaptation.


### Dropdown for DPM / Organic Material

In #UnitObservations , the field `organic_material` classifies DPM (Decomposable Plant Material).

This is added via #DropdownClasses, filtered by the #view #DPMClassDropdown:

```sql
INSERT INTO "metadata"."DropdownClasses" (table_reference,option_nr,label) VALUES
('DPMClassDropdown', 1, 'weinig'),
('DPMClassDropdown', 2, 'matig'),
('DPMClassDropdown', 3, 'veel')
;

DROP VIEW IF EXISTS "inbound"."DPMClassDropdown" CASCADE;
CREATE VIEW "inbound"."DPMClassDropdown" AS
SELECT *
FROM "metadata"."DropdownClasses"
WHERE table_reference = 'DPMClassDropdown'
ORDER BY option_nr ASC
;

GRANT SELECT ON  "inbound"."DPMClassDropdown"  TO  viewer_mnmdb;

```


## Extra: dry-up and mandatory #UnitObservations 

Upon revisiting notes, the field `dried_up` (nl: "droogval") re-surfaced.
This should flag non-water bodies, which should have water, but do not at the time of observation.
Conceptually, though this is usually linked to the REP and FAGs, it can also be diagnosed while passing non-scheduled units.

Furthermore, there was the question to remove the extra checkbox which enables the "poel" field tab.
I was reluctant first, because those fields might save time when skipped, but then thought of a simple way to technically realize the switch (which can be reverted upon demand).
This technical way is to use `(TRUE OR VISIT.link_observation_unit) AS link_observation_unit,` in #view #FieldWork.
The QGIS form was adjusted accordingly.

```sql
ALTER TABLE "inbound"."UnitObservations" ADD COLUMN dried_up boolean;
COMMENT ON COLUMN "inbound"."UnitObservations".dried_up IS E'flag pools which were in dried up state at the time of observation';

```

TODO trying to update `dried_up` on previous Visits-coupled Observations
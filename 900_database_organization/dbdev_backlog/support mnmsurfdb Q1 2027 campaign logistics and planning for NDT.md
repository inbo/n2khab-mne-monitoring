---
aliases:
  - sideload extra mnmsurfdb datacoll activities for Q1 2027 campaign
tags:
  - mnmsurfdb
  - 2027Q1
  - LocationPlannings
  - CampaignPlan
  - sideload
started:
finished:
execution:
status: false
priority:
---

~~quick~~ intervention
to support fieldwork organization by #NDT

received a list of GRTS addresses
request was to visualize those locations to enable clustering and efficient planning of fieldwork excursions.

> [!issue] issue
> there are 4 locations which were not found in the database, i.e. which are not part of the REP (126/131 are found).
> `6229734, 4811998, 5860574, 18680182`

> [!tip] Bonus 
> get info about panelsets, schemes, MHQ, etc. on board.

## The Actual Task

request to #NDT -> turns out surfers will actually be visiting these locations
they are preponed from future panels
and supposed to yield extra data which is supposed to benefit the robustness of quantitative results by increasing sample size now, while we still have capacity.

**Sideload parameters:**
+ 130 grts_address locations
+ of which some are not yet registered as #Locations or #SampleLocations.
+ activity: SURFLENTDATACOLL
+ for three consecutive months: <2027-01-01>, <2027-02-01>, <2027-03-01>
+ must be retained during REP update -> use `FieldCalendars.is_sideload`

## the #CampaignPlan view and map layer

There is a new table, #LocationPlannings, and a corresponding view, `"outbound"."CampaignPlan"` #CampaignPlan.
The purpose of these is to facilitate planning by giving #NDT a visual layer to modify plans on location basis.

Initially, the `CampaignPlan` view contained its own `cluster` field.
However, that field is a duplicate of #LocationInfos `location_cluster`, recently introduced, which is why the latter was coupled to the view.


## sideloading

via Frankenstein script `712_mnmsurfdb_2027Q1_sideload_calendar.R`

```sql
-- SELECT * FROM
UPDATE
"outbound"."FieldCalendars" 
SET 
  is_sideloaded = TRUE, 
  date_suggested = date_start, 
  matching_occasion = 'SURFLENTDATACOLL_' || grts_address::varchar || '_[' 
    || date_interval
WHERE is_sideloaded IS NULL AND date_suggested IS NULL;


-- while we are at it...
UPDATE
"outbound"."FieldCalendars" 
SET 
  is_sideloaded = FALSE
WHERE is_sideloaded IS NULL;

```


## Side Tracks

Found the following useful fields in the REP data which deserve an extra update for all units:

| #SampleUnits |
|---|
| `date_mhq_assessment` |
| `polygon_id` |

The `polygon_id` seem to be associated to #Locations rather than to `SampleUnits`, but just in case there are overlapping polygons of different types I will rather attach them on unit level.


+ [ ] There seems to be an issue with #LocationInfos: not all of the #Locations did have an entry in that table.
	+ [ ] had to add new columns to `mnmsyncdb` for script `115` to work
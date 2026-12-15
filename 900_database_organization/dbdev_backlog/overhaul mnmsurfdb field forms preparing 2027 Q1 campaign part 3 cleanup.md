---
aliases:
tags:
  - mnmsurfdb
  - FieldWork
  - Observations
  - qgis
  - qfield
started: 2026-12-14
finished:
execution: FM
status: false
priority: 10
---


> [!note] Objective
> #mnmsurfdb: remove obsolete fields (after data backup) from #Visits ( #LenticVisits ), #UnitObservations and #MeteorolObservations


+ [x] Exact query batch (mostly drops) can be found in `/900_database_organization/diff_scripts/202612_mnmsurfdb_pt3_cleanup`.
+ [x] Also brought #LoticVisits up to standard.
+ [ ] #views must be adjusted
	+ [x] #FieldWork
	+ [ ] #FieldworkPlanning 

+ [x] precedence columns #precedence_columns 
+ [ ] redirecting views
+ [ ] redirecting cols in views



## <2026-12-15 Tue> meeting
+ ( blue > white > grey > orange ) -> later
+ [X] all sliders
+ [X] new concept: *"clusters"* [A-?]
  + ( ∃ planningsdocument )
  + locatiecluster! +activiteitscluster?+
  + cluster-nesting region/teammember
+ [X] courier service
+ [X] amphibia check
+ ( crassula )

+ [X] =permission_notes= remove from FieldWork view

+ [X] SURFLENTDATACOLL spp-005-nl protocol
  + @NDT: ex ante protocol required?
  + to follow up

+ [X] -- terugvind_tips

+ [X] ontoegankelijkheid eind dynamisch

+ ( issues and relation to =visit_done= )

+ [X] extra notes to "staalnamepunt"

+ float_layer - need not be specified because it is only relevant if it causes contamination

+ [X] make ALL observations non-optional
+ [X] =equipment= -> "wadend"

+ extra documentation
  + review after first campaign

---
aliases:
tags:
  - LocationInfos
  - mnmsyncdb
started: 2026-12-07
finished:
execution:
  - FM
status: false
priority:
---

> [!important] Order of Updates
> Due to the synchronization procedure of #LocationInfos, the order of adjustments below is relevant.
> In particular, it is highly recommended to perform `115_sync_LocationInfos.R` prior to the updates,
> to make sure all databases are synced before adjustments happen.


We have been recording aquatic units which are infested with *Crassula helmsii* for a while now.
*Crassula helmsii* (nl: watercrassula) is an invasive plant species which spreads by spores which stick to shoes and clothing.
Extra care is justified during fieldwork to limit contamination and distribution of the plant during consecutive visits to sequences of infested and non-infested pools.

Up until now, the field for flagging affected ponds was kept in #locevaldb #AquaticTypesVisits.
While this is a rather specific and correct place to store the info (i.e. we capture the data during these visits), information is not synchronized with other databases, nor with repeated visits to the same location.

Therefore, this intervention moves the field `crassula_was_here` and data it contains to the #LocationInfos.
Synchronization across databases is ensured.
Prioritized during [[overhaul mnmsurfdb field forms preparing 2027 Q1 campaign part 1 generation and testing]] to ensure the massive Q1 campaign on #mnmsurfdb can contribute to the field.

On the way, I found that another field form #LocationInfos, `permission_notes` ([[timeline/2026-10-08#New Columns|2026-10-08]]) had not made it through to the SURF project, so I took it along.
This might be because `permission_notes` are intended for #FieldworkPlanning, where they were already present; however, I now think that those will be relevant info for fieldwork as well.


## implementation steps

+ [x] create the extra field in all databases
+ [x] update pre-registered presence of the invasive plant species
+ [x] ensure and test that `115_sync_LocationInfos.R` distributes the new field
+ [x] adjust view #LocevalFieldwork
+ [x] adjust views for #FieldWork in other databases
+ [x] SIDE TRACK of this side track: `permission_notes` have not been added to the #mnmsurfdb #FieldWork / #qgis project yet
+ [ ] add to QGIS
+ [ ] DROP obsolete field in #locevaldb / #AquaticTypesVisits


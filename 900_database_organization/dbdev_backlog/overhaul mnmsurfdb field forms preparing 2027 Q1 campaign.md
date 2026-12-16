---
aliases:
  - 2027 Q1 campaign mnmsurfdb field forms overhaul 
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


## Implementation Steps

The previously used field #forms #fieldforms for capturing #mnmsurfdb #FieldWork were rather extensive. 
This was by purposeful design, since they served a test phase in which we still had to identify relevant information.

Preparing an intense winter campaign, we overhauled these forms.
#NDT has previously collected feedback from all stakeholders, and suggested changes on [[timeline/2026-11-25|2026-11-25]].

A first draft was prepared and deployed to the `testing` mirror, presented and handed over to users on [[timeline/2026-12-04|2026-12-04]] for extensive testing.

> [!note] implementation steps
> These major changes will be deployed in three steps, handled in separate PRs.
>
> 1. *Generation* of novel structural elements and overhaul of user front-end (this note). [[overhaul mnmsurfdb field forms preparing 2027 Q1 campaign part 1 generation and testing|part 1 generation and testing]]
> 2. *Data Consistency:* inconsistencies of prior data input are rectified. [[overhaul mnmsurfdb field forms preparing 2027 Q1 campaign part 2 data consistency|part 2 data consistency]]
> 3. *Clean-up:* outdated/unused fields and tables are removed. [[overhaul mnmsurfdb field forms preparing 2027 Q1 campaign part 3 cleanup|part 3 cleanup]]

-------
## roll-out steps
[[timeline/2026-12-15|2026-12-15]]

+ restore staging
+ perform dailies to sync #LocationInfos (`db_tooldev` branch)
+ emergency backup
+ hand-apply diff scripts step by step
+ re-sync LocationInfos
+ link qgis connection to production
+ distribute


-------
## BACKUP: chat protocols

(to document and validate decisions discussed between #NDT and #FM )
[[archive/overhaul mnmsurfdb field forms 2027Q1 changes chat documentation]]
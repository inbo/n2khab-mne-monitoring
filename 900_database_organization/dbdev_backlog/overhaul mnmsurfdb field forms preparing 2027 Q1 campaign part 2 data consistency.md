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
SELECT DISTINCT log_user, shading FROM "inbound"."SampleContextObservations";
```

Those must be homogenized asap.


+ TODO sampling points
  + [ ] move data from "staalname effectief" (SamplingPoints) -> "staalname doelpunten" (TargetPoints)

+ TODO Protocol:
  + [ ] filter SPPs
  + [ ] add new ones and dummies
  + [ ] make sure default selection works

+ [ ] move data from `submers_coverage` and `submers_pvi` to `_sp` equivalents; consider copying over other fields
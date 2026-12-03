---
aliases:
tags:
started:
finished:
execution:
status: false
priority:
---

It occurred that [[users/users|role]] `planner_mnmdb` has `INSERT` permissions on #FieldCalendars. 
We never add new calendar entries (only UPDATE existing REP FAGs), hence this can be REVOKEd.
However, manually changing this must be tested to avoid breaks.
Ideally the root cause (structure sheets? python script?) would be identified and corrected.
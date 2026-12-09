-- view all kinds of Visits at once
BEGIN;

DROP VIEW IF EXISTS "inbound"."AllVisits" CASCADE;
CREATE VIEW "inbound"."AllVisits" AS
SELECT *
FROM ONLY "inbound"."Visits"
NATURAL FULL JOIN "inbound"."LenticVisits"
NATURAL FULL JOIN "inbound"."LoticVisits"
NATURAL FULL JOIN "inbound"."OtherVisits"
ORDER BY visit_id ASC
;


-- first, erase all default updating activities
CREATE RULE AllVisits_upd0 AS
ON UPDATE TO "inbound"."AllVisits"
DO INSTEAD NOTHING;


GRANT SELECT ON  "inbound"."AllVisits"  TO  viewer_mnmdb;

COMMIT;

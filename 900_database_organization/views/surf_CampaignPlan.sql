
BEGIN;

DROP VIEW IF EXISTS "outbound"."CampaignPlan" CASCADE;
CREATE VIEW "outbound"."CampaignPlan" AS
SELECT
  LOC.*,
  LOPLA.freetext1,
  LOPLA.freetext2,
  LOPLA.future_cluster,
  LOPLA.future_cluster AS cluster,
  LOPLA.location_cluster,
  LOPLA.selector,
  LOPLA.checker,
  LOPLA.datecol
FROM "outbound"."LocationPlannings" AS LOPLA
LEFT JOIN "metadata"."Locations" AS LOC
  ON LOC.location_id = LOPLA.location_id
;


DROP RULE IF EXISTS CampaignPlan_upd0 ON "outbound"."CampaignPlan";
CREATE RULE CampaignPlan_upd0 AS
ON UPDATE TO "outbound"."CampaignPlan"
DO INSTEAD NOTHING
;

DROP RULE IF EXISTS CampaignPlan_upd_LOP ON "outbound"."CampaignPlan";
CREATE RULE CampaignPlan_upd_LOP AS
ON UPDATE TO "outbound"."CampaignPlan"
DO ALSO
 UPDATE "outbound"."LocationPlannings"
 SET
  freetext1 = NEW.freetext1,
  freetext2 = NEW.freetext2,
  future_cluster = NEW.future_cluster,
  location_cluster = NEW.location_cluster,
  selector = NEW.selector,
  checker = NEW.checker,
  datecol = NEW.datecol
 WHERE location_id = OLD.location_id
;


GRANT SELECT ON  "outbound"."CampaignPlan"  TO  viewer_mnmdb;
GRANT UPDATE ON  "outbound"."CampaignPlan"  TO  user_surfdb;

COMMIT;

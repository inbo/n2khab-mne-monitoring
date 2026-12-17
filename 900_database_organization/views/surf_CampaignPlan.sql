
BEGIN;

DROP VIEW IF EXISTS "outbound"."CampaignPlan" CASCADE;
CREATE VIEW "outbound"."CampaignPlan" AS
SELECT
  LOC.*,
  LOPLA.freetext1,
  LOPLA.freetext2,
  LOPLA.cluster,
  LOPLA.cluster AS future_cluster,
  LOPLA.selector,
  LOPLA.checker,
  LOPLA.datecol,
  INFO.locationinfo_id,
  INFO.location_cluster
FROM "outbound"."LocationPlannings" AS LOPLA
LEFT JOIN "metadata"."Locations" AS LOC
  ON LOC.location_id = LOPLA.location_id
LEFT JOIN "outbound"."LocationInfos" AS INFO
  ON LOC.location_id = INFO.location_id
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
  cluster = NEW.cluster,
  selector = NEW.selector,
  checker = NEW.checker,
  datecol = NEW.datecol
 WHERE location_id = OLD.location_id
;


DROP RULE IF EXISTS CampaignPlan_upd_INFO ON "outbound"."CampaignPlan";
CREATE RULE CampaignPlan_upd_INFO AS
ON UPDATE TO "outbound"."CampaignPlan"
DO ALSO
 UPDATE "outbound"."LocationInfos"
 SET
  location_cluster = NEW.location_cluster
 WHERE locationinfo_id = OLD.locationinfo_id
   AND location_id = OLD.location_id
;

GRANT SELECT ON  "outbound"."CampaignPlan"  TO  viewer_mnmdb;
GRANT UPDATE ON  "outbound"."CampaignPlan"  TO  user_surfdb;

COMMIT;

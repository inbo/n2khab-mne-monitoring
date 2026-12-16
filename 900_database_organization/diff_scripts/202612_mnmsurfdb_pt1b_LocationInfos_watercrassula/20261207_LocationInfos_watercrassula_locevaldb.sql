-- This script is to be applied to:
--          *locevaldb*


-- [!!!] run LocationInfos sync script prior to this change

BEGIN;

-- create new column
ALTER TABLE "outbound"."LocationInfos" ADD COLUMN crassula_was_here boolean;
COMMENT ON COLUMN "outbound"."LocationInfos".crassula_was_here IS E'flag aquatic units which are home to invasive Crassula helmsii';

COMMENT ON COLUMN "inbound"."AquaticTypesVisits".crassula_was_here IS E'flag aquatic units which are home to invasive Crassula helmsii -> OBSOLETE moved to LocationInfos';


-- update locations which were already flagged during Visits
-- the `log_update` must be adjusted to ensure the flag gets forwarded to syncdb.
UPDATE "outbound"."LocationInfos"
SET crassula_was_here = TRUE, log_update = now()
WHERE grts_address IN (
  SELECT DISTINCT grts_address
  FROM "inbound"."AquaticTypesVisits"
  WHERE crassula_was_here
)
;


-- [!!!] REPLACE VIEW "inbound"."LocevalFieldwork" from `../views/loceval_LocevalFieldwork.sql`

ABORT; -- deployed 20261215

-- [!!!] run LocationInfos sync script again

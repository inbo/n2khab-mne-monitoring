
/*
 * ATTENTION
 * make sure to select the correct user id (teammember_id) below!
 * > SELECT * FROM "metadata"."TeamMembers";
*/


-- SELECT DISTINCT username, teammember_id FROM "metadata"."TeamMembers";

-- create translation from classes to percentages
CREATE TEMP TABLE class_to_percentage(klasse INT, percentage INT);
INSERT INTO class_to_percentage(klasse, percentage) VALUES 
(1, 0),
(2, 13),
(3, 38),
(4, 63),
(5, 87),
(6, 100)
;


/*==============================================================================*/
-- fields still in use for UnitObservations:

/* informative: only subset of users used class
SELECT DISTINCT log_user, coverage_rate_unit FROM "inbound"."UnitObservations";
 xxx     |                  3
 xxx     |                  2
 xxx     |                  1
 xxx     |                  6
 xxx     |                  5
 xxx     |
*/
BEGIN;

WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers" 
WHERE teammember_id IN (17, 18, 4)
)
-- SELECT grts_address, date_visit, coverage_rate_unit FROM
UPDATE "inbound"."UnitObservations" AS UOBS
SET coverage_rate_unit = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.coverage_rate_unit = c2p.klasse
;


-- SELECT DISTINCT log_user, emergents_unit FROM "inbound"."UnitObservations";
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers" 
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET emergents_unit = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.emergents_unit = c2p.klasse
;


-- SELECT DISTINCT log_user, float_nymphaeids_unit FROM "inbound"."UnitObservations";
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers" 
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET float_nymphaeids_unit = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.float_nymphaeids_unit = c2p.klasse
;

-- SELECT DISTINCT log_user, float_pleustophytes_unit FROM "inbound"."UnitObservations";
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers" 
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET float_pleustophytes_unit = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.float_pleustophytes_unit = c2p.klasse
;

/*==============================================================================*/
-- fields still hanging in UnitObservations, but moved to LenticVisits:
-- SELECT DISTINCT log_user, grts_address, shading FROM "inbound"."UnitObservations";
-- SELECT DISTINCT log_user, grts_address, visit_id, shading FROM "inbound"."LenticVisits" WHERE visit_done;
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers"
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET shading = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.shading = c2p.klasse
;

UPDATE "inbound"."LenticVisits" AS LVIS
SET shading = OBS.shading
FROM (
SELECT DISTINCT visit_id, shading FROM "inbound"."UnitObservations"
) AS OBS
WHERE OBS.visit_id = LVIS.visit_id
  AND OBS.visit_id IS NOT NULL
  AND obs.shading IS NOT NULL
  AND LVIS.shading IS NULL
;



SELECT DISTINCT log_user, submers_coverage FROM "inbound"."UnitObservations";
-- SELECT DISTINCT log_user, grts_address, visit_id, submers_coverage FROM "inbound"."LenticVisits" WHERE visit_done;
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers"
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET submers_coverage = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.submers_coverage = c2p.klasse
;

-- attention: this field is called "submerged_*"
UPDATE "inbound"."LenticVisits" AS LVIS
SET submerged_coverage_sp = OBS.submers_coverage
FROM (
SELECT DISTINCT visit_id, submers_coverage FROM "inbound"."UnitObservations"
) AS OBS
WHERE OBS.visit_id = LVIS.visit_id
  AND OBS.visit_id IS NOT NULL
  AND OBS.submers_coverage IS NOT NULL
  AND LVIS.submerged_coverage_sp IS NULL
;



 -- SELECT DISTINCT log_user, submers_pvi FROM "inbound"."UnitObservations";
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers"
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET submers_pvi = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.submers_pvi = c2p.klasse
;

-- attention: this field is called "submerged_*"
UPDATE "inbound"."LenticVisits" AS LVIS
SET submerged_pvi_sp = OBS.submers_pvi
FROM (
SELECT DISTINCT visit_id, submers_pvi FROM "inbound"."UnitObservations"
) AS OBS
WHERE OBS.visit_id = LVIS.visit_id
  AND OBS.visit_id IS NOT NULL
  AND OBS.submers_pvi IS NOT NULL
--  AND LVIS.submerged_pvi_sp IS NULL
;



-- SELECT DISTINCT log_user, metaphyton_unit FROM "inbound"."UnitObservations";
WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers"
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET metaphyton_unit = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.metaphyton_unit = c2p.klasse
;

UPDATE "inbound"."LenticVisits" AS LVIS
SET metaphyton_sp = OBS.metaphyton_unit
FROM (
SELECT DISTINCT visit_id, metaphyton_unit FROM "inbound"."UnitObservations"
) AS OBS
WHERE OBS.visit_id = LVIS.visit_id
  AND OBS.visit_id IS NOT NULL
  AND OBS.metaphyton_unit IS NOT NULL
  AND LVIS.metaphyton_sp IS NULL
;


/*==============================================================================*/
-- fields to be archived:
\COPY (
SELECT DISTINCT
  VIS.grts_address,
  VIS.stratums,
  VIS.date_visit,
  VIS.activity_group_id,
  UOBS.max_depth_cm,
  UOBS.connectivity,
  UOBS.seep_influence
FROM "inbound"."UnitObservations" UOBS
LEFT JOIN "inbound"."LenticVisits" VIS
  ON (VIS.visit_id = UOBS.visit_id)
  AND (VIS.grts_address = UOBS.grts_address)
  AND VIS.link_observation_unit
) TO '202612_mnmsurfdb_overhaul_backup_poolinfo.csv' With CSV DELIMITER ',' HEADER
;

/*==============================================================================*/
-- specials
SELECT DISTINCT leaf_deposition FROM "inbound"."UnitObservations";
-- compare to organic_material

WITH selected_users AS (
SELECT username FROM "metadata"."TeamMembers"
WHERE teammember_id IN (17, 18, 4)
)
UPDATE "inbound"."UnitObservations" AS UOBS
SET leaf_deposition = c2p.percentage
FROM (SELECT * FROM class_to_percentage) AS c2p
WHERE log_user IN (SELECT username FROM selected_users)
  AND UOBS.leaf_deposition = c2p.klasse
;


-- SELECT DISTINCT organic_material FROM "inbound"."UnitObservations";
UPDATE "inbound"."UnitObservations"
SET organic_material =
 (
 CASE WHEN organic_material IS NULL THEN '' ELSE organic_material || '; ' END
 || '[leaf depo: ' || leaf_deposition::varchar || ']'
)
WHERE leaf_deposition IS NOT NULL
  AND leaf_deposition > 0
  AND organic_material NOT LIKE '%leaf depo%'
;

ABORT; -- deployed 20261215

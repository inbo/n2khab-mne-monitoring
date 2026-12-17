
BEGIN;

INSERT INTO "outbound"."LocationInfos"
  (log_creator, log_creation, log_user, log_update, location_id, grts_address)
SELECT
  'maintenance' AS log_creator,
  current_timestamp(3) AS log_creation,
  'maintenance' AS log_user,
  current_timestamp(3) AS log_update,
  location_id, grts_address
FROM "metadata"."Locations"
WHERE grts_address NOT IN (
  SELECT DISTINCT grts_address
  FROM "outbound"."LocationInfos"
)
;


CREATE TEMP TABLE temp_cluster_update AS
SELECT grts_address, location_cluster
FROM (VALUES
  (48897,'A d01'),
  (9321121,'A d01'),
  (52772809,'A d01'),
  (14303177,'A d01'),
  (255241,'A d01'),
  (857769,'A d01'),
  (1386153,'A d01'),
  (902185,'A d01'),
  (10907414,'A d01'),
  (20807190,'A d01'),
  (19512253,'A d01'),
  (572349,'A d01'),
  (3113917,'A d01'),
  (1806302,'A d02'),
  (55458526,'A d02'),
  (16937694,'A d02'),
  (1736414,'A d02'),
  (2084574,'A d02'),
  (20774622,'A d02'),
  (7545533,'A d02'),
  (197342,'A d02'),
  (1639134,'A d02'),
  (1770206,'A d02'),
  (4911805,'A d02'),
  (2605790,'A d02'),
  (759262,'A d03'),
  (2977246,'A d03'),
  (3763678,'A d03'),
  (4811998,'A d03'),
  (5860574,'A d03'),
  (501982,'A d03'),
  (1120478,'A d03'),
  (1284318,'A d03'),
  (617774,'A d03'),
  (906654,'A d03'),
  (6886814,'A d03'),
  (4411806,'A d03'),
  (51263134,'A d03'),
  (22031006,'A d03'),
  (222878,'A d03'),
  (3648158,'A d03'),
  (54531374,'B d04'),
  (762158,'B d04'),
  (9883950,'B d04'),
  (2258078,'B d04'),
  (3416878,'B d04'),
  (2333486,'B d04'),
  (3447598,'B d04'),
  (301614,'B d04'),
  (2468398,'B d04'),
  (55700526,'B d04'),
  (2076662,'B d04'),
  (218158,'B d04'),
  (46780406,'B d04'),
  (2248694,'B d04'),
  (50064118,'B d05'),
  (1537582,'B d05'),
  (6757102,'B d05'),
  (3598062,'B d05'),
  (231150,'B d05'),
  (10770158,'B d05'),
  (55199862,'B d05'),
  (1988334,'B d05'),
  (18680182,'B d05'),
  (7244918,'B d05'),
  (13626486,'B d05'),
  (893046,'B d05'),
  (19205238,'B d05'),
  (1685462,'B d06'),
  (452054,'B d06'),
  (2606838,'B d06'),
  (1554390,'B d06'),
  (681846,'B d06'),
  (53516150,'B d06'),
  (11757430,'B d06'),
  (812918,'B d06'),
  (5465974,'B d06'),
  (10662230,'B d06'),
  (454998,'B d06'),
  (2581814,'B d06'),
  (2197778,'C d07'),
  (3098898,'C d07'),
  (3901714,'C d07'),
  (842210,'C d07'),
  (2393618,'C d07'),
  (12420626,'C d07'),
  (602258,'C d07'),
  (925842,'C d07'),
  (7856546,'C d07'),
  (529234,'C d07'),
  (48089490,'C d07'),
  (53425298,'C d07'),
  (2492114,'C d08'),
  (22021842,'C d08'),
  (14026450,'C d08'),
  (8578898,'C d08'),
  (1675858,'C d08'),
  (2623314,'C d08'),
  (2715218,'C d08'),
  (3851858,'C d08'),
  (11035634,'C d08'),
  (6033970,'C d08'),
  (2840370,'C d08'),
  (3234802,'C d08'),
  (452914,'C d09'),
  (1239346,'C d09'),
  (8005938,'C d09'),
  (33958194,'C d09'),
  (47868210,'C d09'),
  (50260274,'C d09'),
  (2025778,'C d09'),
  (7006514,'C d09'),
  (1382706,'C d09'),
  (1999154,'C d09'),
  (10991922,'C d09'),
  (377138,'C d09'),
  (50909490,'C d09'),
  (1012434,'C d10'),
  (1823954,'C d10'),
  (2814902,'C d10'),
  (3764918,'C d10'),
  (4358630,'C d10'),
  (2150070,'C d10'),
  (3514038,'C d10'),
  (687846,'C d10'),
  (50634422,'C d10'),
  (10211046,'C d10'),
  (6229734,'C d10')
) AS v(grts_address, location_cluster)
;


UPDATE "outbound"."LocationInfos" AS TRGTAB
  SET location_cluster = CASE WHEN TRGTAB.location_cluster IS NULL THEN '' ELSE TRGTAB.location_cluster || ', ' END
    || SRCTAB.location_cluster
FROM temp_cluster_update AS SRCTAB
WHERE SRCTAB.grts_address = TRGTAB.grts_address
;


UPDATE "outbound"."LocationPlannings" AS TRGTAB
  SET cluster = CASE WHEN TRGTAB.cluster IS NULL THEN '' ELSE TRGTAB.cluster || ', ' END
    || SRCTAB.location_cluster
FROM temp_cluster_update AS SRCTAB
WHERE SRCTAB.grts_address = TRGTAB.grts_address
;

DROP TABLE temp_cluster_update;

COMMIT;

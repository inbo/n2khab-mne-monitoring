BEGIN;

SET standard_conforming_strings = ON;

DROP TABLE IF EXISTS "outbound"."LocationPlannings" CASCADE;

CREATE TABLE "outbound"."LocationPlannings"();

COMMENT ON TABLE "outbound"."LocationPlannings" IS E'helper table for campaign planning NDT';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN locationplanning_id int NOT NULL PRIMARY KEY;
COMMENT ON COLUMN "outbound"."LocationPlannings".locationplanning_id IS E'location info index (technical)';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN location_id int;
COMMENT ON COLUMN "outbound"."LocationPlannings".location_id IS E'the technical sequence of all locations';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN grts_address int NOT NULL CHECK (grts_address > 0);
COMMENT ON COLUMN "outbound"."LocationPlannings".grts_address IS E'GRTS address (`final`, i.e. after prior replacements)';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN freetext1 varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".freetext1 IS E'free note 1';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN freetext2 varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".freetext2 IS E'free note 2';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN cluster varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".cluster IS E'cluster';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN selector boolean;
COMMENT ON COLUMN "outbound"."LocationPlannings".selector IS E'selection for this campaign';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN checker boolean;
COMMENT ON COLUMN "outbound"."LocationPlannings".checker IS E'check';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN datecol date;
COMMENT ON COLUMN "outbound"."LocationPlannings".datecol IS E'date';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN strata varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".strata IS E'nan';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN panelset varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".panelset IS E'nan';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN panel varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".panel IS E'nan';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN sampling_years varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".sampling_years IS E'nan';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN unit_assessment varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".unit_assessment IS E'nan';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN unit_date varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".unit_date IS E'nan';

ALTER TABLE "outbound"."LocationPlannings" ADD COLUMN info varchar;
COMMENT ON COLUMN "outbound"."LocationPlannings".info IS E'nan';



-- sequence locationplanning_id
CREATE SEQUENCE "outbound".seq_locationplanning_id
INCREMENT BY 1
MINVALUE 0
MAXVALUE 2147483647
START WITH 1
CACHE 1
NO CYCLE
OWNED BY "outbound"."LocationPlannings".locationplanning_id;
ALTER TABLE "outbound"."LocationPlannings" ALTER COLUMN locationplanning_id
 SET DEFAULT nextval('outbound.seq_locationplanning_id'::regclass);

GRANT USAGE ON SEQUENCE "outbound"."seq_locationplanning_id" TO viewer_mnmdb;
GRANT SELECT ON SEQUENCE "outbound"."seq_locationplanning_id" TO viewer_mnmdb;

GRANT SELECT ON "outbound"."LocationPlannings" TO viewer_mnmdb;
GRANT UPDATE ON "outbound"."LocationPlannings" TO user_surfdb;


INSERT INTO "outbound"."LocationPlannings" (location_id, grts_address)
SELECT DISTINCT location_id, grts_address
FROM "metadata"."Locations"
WHERE grts_address IS NOT NULL
  AND grts_address NOT IN (
    SELECT DISTINCT grts_address
    FROM "outbound"."LocationPlannings"
  )
GROUP BY location_id, grts_address
;


UPDATE "outbound"."LocationPlannings"
SET selector = TRUE
WHERE grts_address IN (
7545533,
1685462,
687846,
1304366,
8984882,
602258,
47868210,
8578898,
1806302,
50634422,
377138,
50909490,
452914,
218158,
1382706,
902185,
50064118,
529234,
1012434,
301614,
51263134,
1554390,
197342,
1639134,
1770206,
1999154,
54531374,
1823954,
501982,
759262,
1120478,
1284318,
2977246,
3763678,
2814902,
55458526,
46780406,
925842,
2197778,
2715218,
3098898,
3851858,
11035634,
48089490,
55199862,
1675858,
1239346,
4911805,
1736414,
2084574,
3598062,
7244918,
1988334,
6033970,
2492114,
22021842,
14026450,
10662230,
2840370,
6229734,
6886814,
13626486,
11757430,
19512253,
22031006,
4811998,
4411806,
14303177,
5860574,
16937694,
18680182,
2076662,
3416878,
893046,
452054,
2150070,
2606838,
8005938,
50260274,
20774622,
48897,
222878,
231150,
255241,
454998,
572349,
617774,
681846,
762158,
812918,
842210,
857769,
906654,
1386153,
1537582,
2025778,
2248694,
2258078,
2333486,
2393618,
2468398,
2581814,
2605790,
2623314,
3113917,
3234802,
3447598,
3514038,
3648158,
3764918,
3901714,
4358630,
5465974,
6757102,
7006514,
7856546,
9321121,
9883950,
10211046,
10770158,
10907414,
10991922,
12420626,
19205238,
20807190,
33958194,
52772809,
53425298,
53516150,
55700526
);

ABORT; -- deployed 20261216

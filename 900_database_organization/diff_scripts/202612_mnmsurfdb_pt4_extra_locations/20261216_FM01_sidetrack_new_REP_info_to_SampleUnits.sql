BEGIN;

ALTER TABLE "outbound"."SampleUnits" ADD COLUMN date_mhq_assessment date;
COMMENT ON COLUMN "outbound"."SampleUnits".date_mhq_assessment IS E'date of last (MHQ) assessment';

ALTER TABLE "outbound"."SampleUnits" ADD COLUMN polygon_id varchar;
COMMENT ON COLUMN "outbound"."SampleUnits".polygon_id IS E'polygon id in AquaMorph/AquaChem';


ABORT; -- deployed on 20261216

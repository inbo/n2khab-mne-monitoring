BEGIN;

ALTER TABLE "transfer"."ReplacementData"
ALTER COLUMN loceval_date
SET NOT NULL;

ABORT; -- deployed 20261215

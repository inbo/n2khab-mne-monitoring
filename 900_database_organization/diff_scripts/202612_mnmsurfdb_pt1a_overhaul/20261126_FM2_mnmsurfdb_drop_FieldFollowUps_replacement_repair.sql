BEGIN;

ALTER TABLE "inbound"."FieldFollowUps"
DROP COLUMN replacement;

ALTER TABLE "inbound"."FieldFollowUps"
DROP COLUMN repair;

ABORT; -- deployed 20261215

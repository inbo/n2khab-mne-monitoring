BEGIN;

ALTER TABLE "outbound"."FieldCalendars"
DROP COLUMN notes;

ABORT; -- deployed 20261215

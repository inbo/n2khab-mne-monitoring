-- This script is to be applied to:
--          *locevaldb*


BEGIN;

ALTER TABLE "outbound"."LocationInfos" ADD COLUMN crassula_was_here boolean;
COMMENT ON COLUMN "outbound"."LocationInfos".crassula_was_here IS E'flag aquatic units which are home to invasive Crassula helmsii';

ABORT; -- deployed 20261215

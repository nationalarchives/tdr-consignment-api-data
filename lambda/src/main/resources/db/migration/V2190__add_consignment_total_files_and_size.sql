-- Totals are stored when a consignment is exported so that reporting does not need to
-- aggregate File and FileMetadata for every consignment. NULL means not yet calculated.
-- Existing exported consignments are backfilled by scripts/backfill_consignment_totals.sql.
ALTER TABLE public."Consignment"
  ADD COLUMN IF NOT EXISTS "TotalFiles" integer,
  ADD COLUMN IF NOT EXISTS "TotalFileSize" bigint;

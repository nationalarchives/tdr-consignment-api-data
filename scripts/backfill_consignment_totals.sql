-- One-off backfill of "Consignment"."TotalFiles" and "TotalFileSize" for exported consignments.
-- Too slow to run as a migration (the migration lambda has a 60 second timeout), so run manually
-- against each environment, off-peak, after migration V2190 has run and the consignment API that
-- stores totals on export has been deployed.
--
-- Only consignments with NULL totals are updated, so the script is safe to re-run and will not
-- overwrite totals stored by the API.
WITH targets AS (
  SELECT "ConsignmentId"
  FROM public."Consignment"
  WHERE "ExportDatetime" IS NOT NULL AND "TotalFiles" IS NULL
),
file_counts AS (
  SELECT f."ConsignmentId", count(*) AS total_files
  FROM public."File" f
  JOIN targets t ON t."ConsignmentId" = f."ConsignmentId"
  WHERE f."FileType" = 'File'
  GROUP BY f."ConsignmentId"
),
file_sizes AS (
  SELECT f."ConsignmentId", sum(fm."Value"::bigint) AS total_file_size
  FROM public."FileMetadata" fm
  JOIN public."File" f ON f."FileId" = fm."FileId"
  JOIN targets t ON t."ConsignmentId" = f."ConsignmentId"
  WHERE fm."PropertyName" = 'ClientSideFileSize'
  GROUP BY f."ConsignmentId"
)
UPDATE public."Consignment" c
SET "TotalFiles"    = COALESCE(fc.total_files, 0),
    "TotalFileSize" = COALESCE(fs.total_file_size, 0)
FROM targets t
LEFT JOIN file_counts fc ON fc."ConsignmentId" = t."ConsignmentId"
LEFT JOIN file_sizes fs ON fs."ConsignmentId" = t."ConsignmentId"
WHERE c."ConsignmentId" = t."ConsignmentId";

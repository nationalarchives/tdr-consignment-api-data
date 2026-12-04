-- Indexes to support reporting queries (tdr-reporting).

-- Consignment metadata is looked up by consignment id when resolving the 'consignments' GraphQL query.
CREATE INDEX IF NOT EXISTS consignmentmetadata_consignmentid_propertyname_idx
ON public."ConsignmentMetadata"
USING btree ("ConsignmentId", "PropertyName");

-- The file check failures report filters FileStatus on non-success values within a date range.
-- Partial index keeps it small as the vast majority of statuses are 'Success'.
CREATE INDEX IF NOT EXISTS filestatus_failures_createddatetime_statustype_idx
ON public."FileStatus"
USING btree ("CreatedDatetime", "StatusType")
WHERE "Value" <> 'Success';

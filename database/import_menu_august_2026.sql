/*
  RETIRED - DO NOT EXECUTE AS A DATA IMPORT.

  This legacy script previously wrote directly to SQL Server and bypassed
  authenticated tenant context. Excel imports are now accepted only by
  POST /api/imports/excel. The API derives HouseholdId from the validated
  caller context and performs the import transactionally.

  This file intentionally contains no USE statement and no data/schema DML.
*/
THROW 58200, 'Direct SQL workbook imports are retired. Use the authenticated FamilyRecipes API endpoint /api/imports/excel.', 1;

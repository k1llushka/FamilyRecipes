USE FamilyRecipesDB;
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF OBJECT_ID(N'dbo.IngredientCategories',N'U') IS NULL
 BEGIN
  CREATE TABLE dbo.IngredientCategories(
   Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_IngredientCategories PRIMARY KEY,
   Name nvarchar(60) NOT NULL CONSTRAINT UQ_IngredientCategories_Name UNIQUE,
   SortOrder int NOT NULL CONSTRAINT DF_IngredientCategories_Sort DEFAULT(0));
 END;
 IF COL_LENGTH(N'dbo.IngredientCatalog',N'CategoryId') IS NULL
  ALTER TABLE dbo.IngredientCatalog ADD CategoryId int NULL;
 IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_IngredientCatalog_IngredientCategories')
  ALTER TABLE dbo.IngredientCatalog ADD CONSTRAINT FK_IngredientCatalog_IngredientCategories FOREIGN KEY(CategoryId) REFERENCES dbo.IngredientCategories(Id) ON DELETE SET NULL;
 MERGE dbo.IngredientCategories AS target USING (VALUES
  (CONVERT(nvarchar(60),0x1C044F0441043E042000380420003F044204380446043004),10),(CONVERT(nvarchar(60),0x20044B0431043004),20),(CONVERT(nvarchar(60),0x1E0432043E0449043804),30),(CONVERT(nvarchar(60),0x2404400443043A0442044B04),40),(CONVERT(nvarchar(60),0x1C043E043B043E0447043D044B04350420003F0440043E04340443043A0442044B04),50),
  (CONVERT(nvarchar(60),0x110430043A0430043B0435044F04),60),(CONVERT(nvarchar(60),0x1A04400443043F044B042000380420003C0430043A04300440043E043D044B04),70),(CONVERT(nvarchar(60),0x21043F043504460438043804),80),(CONVERT(nvarchar(60),0x25043B043504310420003804200032044B043F04350447043A043004),90),(CONVERT(nvarchar(60),0x1F0440043E04470435043504),100)
 ) AS source(Name,SortOrder) ON target.SortOrder=source.SortOrder
 WHEN MATCHED THEN UPDATE SET SortOrder=source.SortOrder
 WHEN NOT MATCHED THEN INSERT(Name,SortOrder) VALUES(source.Name,source.SortOrder);
 ;WITH SourceCategories AS (
  SELECT r.ProductName, MIN(CASE
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'мясо и птица',N'мясо',N'птица') THEN N'Мясо и птица'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'рыба',N'рыба и морепродукты') THEN N'Рыба'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'овощи',N'овощи и зелень') THEN N'Овощи'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'фрукты',N'фрукты и ягоды') THEN N'Фрукты'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'молочные продукты',N'молочное') THEN N'Молочные продукты'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'крупы и макароны',N'крупы',N'макароны') THEN N'Крупы и макароны'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'специи',N'приправы') THEN N'Специи'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'хлеб и выпечка',N'хлеб') THEN N'Хлеб и выпечка'
   WHEN LOWER(LTRIM(RTRIM(r.Category))) IN (N'бакалея',N'прочее') THEN N'Бакалея'
   ELSE NULL END) AS CategoryName
  FROM dbo.ImportedShoppingReferences r WHERE r.Category IS NOT NULL GROUP BY r.ProductName
 )
 UPDATE i SET CategoryId=c.Id FROM dbo.IngredientCatalog i JOIN SourceCategories s ON LOWER(i.Name)=LOWER(s.ProductName) JOIN dbo.IngredientCategories c ON c.Name=s.CategoryName WHERE s.CategoryName IS NOT NULL AND i.CategoryId IS NULL;
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;

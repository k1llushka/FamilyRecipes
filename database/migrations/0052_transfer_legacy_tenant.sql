-- Definition only; do not execute against production without an approved change window.
IF OBJECT_ID(N'dbo.TenantTransferLog',N'U') IS NULL
CREATE TABLE dbo.TenantTransferLog(Id bigint IDENTITY PRIMARY KEY,OperatorUserId int NOT NULL,TargetHouseholdId int NOT NULL,Confirmation nvarchar(200) NOT NULL,StartedAt datetime2 NOT NULL,CompletedAt datetime2 NULL,Result nvarchar(32) NOT NULL,RowsBefore bigint NOT NULL,RowsMoved bigint NOT NULL,ErrorText nvarchar(2000) NULL);
GO
CREATE OR ALTER PROCEDURE dbo.TransferLegacyTenant
 @TargetHouseholdId int,
 @OperatorUserId int,
 @Confirmation nvarchar(200),
 @Preview bit=1
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @TargetHouseholdId<=0 OR NULLIF(@Confirmation,N'') IS NULL THROW 51101,'Explicit target and confirmation are required.',1;
 IF NOT EXISTS (SELECT 1 FROM dbo.Households h JOIN dbo.HouseholdMemberships m ON m.HouseholdId=h.Id WHERE h.Id=@TargetHouseholdId AND h.OwnerUserId=m.UserId AND m.UserId=@OperatorUserId AND m.Role=N'Owner') THROW 51102,'Operator must be the target household owner.',1;
 IF NOT EXISTS (SELECT 1 FROM dbo.AppUsers WHERE Id=@OperatorUserId AND IsActive=1) THROW 51103,'Operator is not active.',1;
 IF @Preview=1 BEGIN SELECT N'PREVIEW' Result,@TargetHouseholdId TargetHouseholdId,@OperatorUserId OperatorUserId; RETURN; END;
 BEGIN TRAN;
 EXEC sys.sp_getapplock @Resource=N'FamilyRecipes.LegacyTransfer',@LockMode=N'Exclusive',@LockOwner=N'Transaction',@LockTimeout=0;
 DECLARE @before bigint=(SELECT COUNT_BIG(*) FROM dbo.Dishes WHERE HouseholdId=0);
 INSERT dbo.TenantTransferLog(OperatorUserId,TargetHouseholdId,Confirmation,StartedAt,Result,RowsBefore,RowsMoved) VALUES(@OperatorUserId,@TargetHouseholdId,@Confirmation,SYSUTCDATETIME(),N'Started',@before,0);
 DECLARE @sql nvarchar(max);
 DECLARE @tables TABLE(Name sysname); INSERT @tables VALUES(N'FamilyMembers'),(N'Dishes'),(N'IngredientCatalog'),(N'MenuPlans'),(N'PantryItems'),(N'PlanningShoppingLists'),(N'BudgetSettings'),(N'NutritionSettings'),(N'Recipes'),(N'ShoppingLists'),(N'AppSettings');
 DECLARE @n sysname; DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @tables; OPEN c; FETCH NEXT FROM c INTO @n;
 WHILE @@FETCH_STATUS=0 BEGIN IF OBJECT_ID(N'dbo.'+@n,N'U') IS NOT NULL AND COL_LENGTH(N'dbo.'+@n,N'HouseholdId') IS NOT NULL BEGIN SET @sql=N'UPDATE dbo.'+QUOTENAME(@n)+N' SET HouseholdId=@h WHERE HouseholdId=0;'; EXEC sp_executesql @sql,N'@h int',@TargetHouseholdId; END; FETCH NEXT FROM c INTO @n; END CLOSE c; DEALLOCATE c;
 UPDATE dbo.TenantTransferLog SET Result=N'Committed',CompletedAt=SYSUTCDATETIME(),RowsMoved=@before WHERE OperatorUserId=@OperatorUserId AND TargetHouseholdId=@TargetHouseholdId AND Result=N'Started';
 COMMIT;
END;
GO

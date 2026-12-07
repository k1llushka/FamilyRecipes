using Microsoft.Data.SqlClient;
using Xunit;

namespace FamilyRecipes.Api.Tests;

[Collection(TenantPreferencesSqlCollection.Name)]
public sealed class TenantFkSqlTests
{
    [Fact]
    public async Task Composite_tenant_foreign_keys_reject_cross_household_rows()
    {
        var a = await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        var b = await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic B");
        await using var connection = new SqlConnection(SqlTestDatabase.GetRequiredConnectionString());
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
IF DB_NAME() <> N'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1;
SET XACT_ABORT OFF;
DECLARE @hhA int=@a, @hhB int=@b;
DECLARE @dishA int, @ingB int, @listA int, @planA int, @meal int;
SELECT TOP(1) @dishA=Id FROM dbo.Dishes WHERE HouseholdId=@hhA ORDER BY Id;
SELECT TOP(1) @ingB=Id FROM dbo.IngredientCatalog WHERE HouseholdId=@hhB ORDER BY Id;
SELECT TOP(1) @listA=ListID FROM dbo.ShoppingLists WHERE HouseholdId=@hhA ORDER BY ListID;
SELECT TOP(1) @planA=Id FROM dbo.MenuPlans WHERE HouseholdId=@hhA ORDER BY Id;
SELECT TOP(1) @meal=Id FROM dbo.MealTypes ORDER BY Id;
IF @dishA IS NULL OR @ingB IS NULL
BEGIN
    IF NOT EXISTS(SELECT 1 FROM dbo.DishCategories WHERE [Key]=N'Salads') INSERT dbo.DishCategories([Key],Name,IsActive) VALUES(N'Salads',N'Салаты',1);
    DECLARE @cat int=(SELECT TOP(1) Id FROM dbo.DishCategories ORDER BY Id);
    INSERT dbo.Dishes(Name,CategoryId,Status,IsActive,HouseholdId) VALUES(CONCAT(N'FK dish A ',NEWID()),@cat,N'NeedsCompletion',1,@hhA);
    SET @dishA=SCOPE_IDENTITY();
    INSERT dbo.IngredientCatalog(Name,DefaultUnit,IsActive,HouseholdId) VALUES(CONCAT(N'FK ing B ',NEWID()),N'г',1,@hhB);
    SET @ingB=SCOPE_IDENTITY();
END
IF @listA IS NULL
BEGIN
    INSERT dbo.ShoppingLists(Title,CreatedAt,HouseholdId) VALUES(CONCAT(N'FK list A ',NEWID()),SYSUTCDATETIME(),@hhA);
    SET @listA=SCOPE_IDENTITY();
END
DECLARE @failures int=0;
BEGIN TRY INSERT dbo.DishIngredients(DishId,IngredientId,Quantity,Unit,HouseholdId) VALUES(@dishA,@ingB,1,N'g',@hhA); SET @failures=@failures+1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
BEGIN TRY INSERT dbo.ShoppingItems(ListID,Name,Quantity,Unit,IsChecked,HouseholdId) VALUES(@listA,N'cross',1,N'шт.',0,@hhB); SET @failures=@failures+1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
IF @planA IS NOT NULL AND @meal IS NOT NULL
BEGIN
    DECLARE @dishB int=(SELECT TOP(1) Id FROM dbo.Dishes WHERE HouseholdId=@hhB ORDER BY Id);
    IF @dishB IS NULL
    BEGIN
        DECLARE @catB int=(SELECT TOP(1) Id FROM dbo.DishCategories ORDER BY Id);
        INSERT dbo.Dishes(Name,CategoryId,Status,IsActive,HouseholdId) VALUES(CONCAT(N'FK dish B ',NEWID()),@catB,N'NeedsCompletion',1,@hhB);
        SET @dishB=SCOPE_IDENTITY();
    END
    BEGIN TRY INSERT dbo.MenuEntries(MenuPlanId,Date,MealTypeId,DishId,PortionGramsPerPerson,PlannedServings,GroupId,IsReheated,IsLocked,HouseholdId) VALUES(@planA,'2049-01-01',@meal,@dishB,100,1,NEWID(),0,0,@hhA); SET @failures=@failures+1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
END
IF @failures<>0 THROW 59992,'Cross-tenant composite FK insert was accepted.',1;
SELECT @failures;
""", connection);
        command.Parameters.AddWithValue("@a", a.HouseholdId);
        command.Parameters.AddWithValue("@b", b.HouseholdId);
        var failures = Convert.ToInt32(await command.ExecuteScalarAsync());
        Assert.Equal(0, failures);
    }
}

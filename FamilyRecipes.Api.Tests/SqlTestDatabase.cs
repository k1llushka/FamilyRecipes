using System.Data.Common;
using System.Security.Claims;
using Microsoft.Data.SqlClient;
using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Tests;

internal static class SqlTestDatabase
{
    public const string RequiredDatabase = "FamilyRecipes_TenantTests_FK";

    public static string GetRequiredConnectionString()
    {
        var connection=Environment.GetEnvironmentVariable("FR_TEST_CONNECTION")
            ??throw new InvalidOperationException("Set FR_TEST_CONNECTION to the isolated FamilyRecipes_TenantTests_FK database before running SQL integration tests.");
        var parsed=new DbConnectionStringBuilder{ConnectionString=connection};
        var database=Convert.ToString(parsed.ContainsKey("Initial Catalog")?parsed["Initial Catalog"]:parsed.ContainsKey("Database")?parsed["Database"]:null);
        if(!string.Equals(database,RequiredDatabase,StringComparison.OrdinalIgnoreCase))throw new InvalidOperationException($"SQL tests refuse database '{database}'. Required: {RequiredDatabase}.");
        return connection;
    }

    public static async Task<(int HouseholdId,int UserId)> GetSyntheticOwnerAsync(string householdPrefix)
    {
        var connection=GetRequiredConnectionString();
        await using var sql=new SqlConnection(connection);await sql.OpenAsync();
        await using var command=new SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; SELECT TOP (1) h.Id,h.OwnerUserId FROM dbo.Households h JOIN dbo.AppUsers u ON u.Id=h.OwnerUserId AND u.IsActive=1 JOIN dbo.HouseholdMemberships m ON m.HouseholdId=h.Id AND m.UserId=u.Id WHERE h.Name LIKE @prefix AND m.Role=N'Owner' ORDER BY h.Id DESC;",sql);
        command.Parameters.AddWithValue("@prefix",householdPrefix+"%");
        await using var reader=await command.ExecuteReaderAsync();
        if(!await reader.ReadAsync())throw new InvalidOperationException($"No active synthetic owner fixture was found for '{householdPrefix}' in {RequiredDatabase}.");
        return(reader.GetInt32(0),reader.GetInt32(1));
    }

    public static async Task EnsureSyntheticDishCategoryAsync(string key,string name)
    {
        var connection=GetRequiredConnectionString();
        await using var sql=new SqlConnection(connection);await sql.OpenAsync();
        await using var command=new SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; IF NOT EXISTS(SELECT 1 FROM dbo.DishCategories WHERE [Key]=@key) INSERT dbo.DishCategories([Key],Name,IsActive) VALUES(@key,@name,1);",sql);
        command.Parameters.AddWithValue("@key",key);command.Parameters.AddWithValue("@name",name);
        await command.ExecuteNonQueryAsync();
    }

    public static async Task<(FamilyRecipesContext Db, Microsoft.EntityFrameworkCore.Storage.IDbContextTransaction Tx)> BeginAsync()
    {
        var connection=GetRequiredConnectionString();

        var options = new DbContextOptionsBuilder<FamilyRecipesContext>().UseSqlServer(connection).Options;
        int householdId;
        await using (var sql = new SqlConnection(connection))
        {
            await sql.OpenAsync();
            await using var command = new SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990, 'SQL integration test connected to an unexpected database.', 1; SELECT TOP (1) h.[Id] FROM dbo.Households h WHERE NOT EXISTS (SELECT 1 FROM dbo.FamilyMembers f WHERE f.HouseholdId=h.Id) ORDER BY h.[Id]", sql);
            householdId = Convert.ToInt32(await command.ExecuteScalarAsync());
        }
        if (householdId <= 0)
            throw new InvalidOperationException("The isolated SQL test database has no synthetic household fixture.");
        var identity = new ClaimsIdentity([new Claim("household_id", householdId.ToString()), new Claim("sub", "integration-test")], "tenant-test");
        var accessor = new TestHttpContextAccessor { HttpContext = new DefaultHttpContext { User = new ClaimsPrincipal(identity) } };
        var tenant = new TenantContext(accessor);
        if (tenant.HouseholdId != householdId)
            throw new InvalidOperationException($"Test tenant context was not established for household {householdId}.");
        var db = new FamilyRecipesContext(options, tenant);
        var tx = await db.Database.BeginTransactionAsync();
        return (db, tx);
    }

    private sealed class TestHttpContextAccessor : IHttpContextAccessor
    {
        public HttpContext? HttpContext { get; set; }
    }
}

using Microsoft.Data.SqlClient;
using Xunit;

namespace FamilyRecipes.Api.Tests;

[CollectionDefinition("SQL tenant integration", DisableParallelization = true)]
public sealed class TenantPreferencesSqlCollection : ICollectionFixture<TenantPreferencesSqlFixture>
{
    public const string Name = "SQL tenant integration";
}

public sealed class TenantPreferencesSqlFixture : IAsyncLifetime
{
    public async Task InitializeAsync()
    {
        var connectionString = SqlTestDatabase.GetRequiredConnectionString();
        var migrationPath = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "database", "migrations", "009_household_preferences.sql"));
        var migration = await File.ReadAllTextAsync(migrationPath);
        await using var connection = new SqlConnection(connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand(migration, connection) { CommandTimeout = 60 };
        await command.ExecuteNonQueryAsync();
        // A second pass verifies idempotency in the same isolated database.
        await command.ExecuteNonQueryAsync();
        await using var verify = new SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'Migration test connected to an unexpected database.',1; SELECT CASE WHEN OBJECT_ID(N'dbo.HouseholdMenuGenerationRules',N'U') IS NOT NULL AND (SELECT COUNT(*) FROM sys.foreign_keys WHERE parent_object_id=OBJECT_ID(N'dbo.HouseholdMenuGenerationRules') AND is_disabled=0 AND is_not_trusted=0)=2 AND EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.BudgetSettings') AND name=N'UX_BudgetSettings_Household' AND is_unique=1) AND EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.NutritionSettings') AND name=N'UX_NutritionSettings_Household' AND is_unique=1) AND EXISTS(SELECT 1 FROM sys.key_constraints pk JOIN sys.index_columns ic1 ON ic1.object_id=pk.parent_object_id AND ic1.index_id=pk.unique_index_id AND ic1.key_ordinal=1 JOIN sys.index_columns ic2 ON ic2.object_id=pk.parent_object_id AND ic2.index_id=pk.unique_index_id AND ic2.key_ordinal=2 WHERE pk.parent_object_id=OBJECT_ID(N'dbo.AppSettings') AND pk.type=N'PK' AND COL_NAME(ic1.object_id,ic1.column_id)=N'HouseholdId' AND COL_NAME(ic2.object_id,ic2.column_id)=N'Key') THEN 1 ELSE 0 END;", connection);
        if (Convert.ToInt32(await verify.ExecuteScalarAsync()) != 1)
            throw new InvalidOperationException("009 SQL postconditions failed in FamilyRecipes_TenantTests_FK.");
        await using var counts = new SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'Migration report connected to an unexpected database.',1; SELECT DB_NAME(),(SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0),(SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled=0 AND is_not_trusted=0);", connection);
        await using var reader = await counts.ExecuteReaderAsync();
        if (await reader.ReadAsync())
            Console.WriteLine($"TEST_DB_SCHEMA name={reader.GetString(0)} tables={reader.GetInt32(1)} enabled_trusted_foreign_keys={reader.GetInt32(2)}");
    }

    public Task DisposeAsync() => Task.CompletedTask;
}

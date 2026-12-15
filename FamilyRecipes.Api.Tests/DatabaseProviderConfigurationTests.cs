using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Xunit;

namespace FamilyRecipes.Api.Tests;

public sealed class DatabaseProviderConfigurationTests
{
    [Fact]
    public void GetDatabaseProvider_DefaultsToSqlServer_WhenNoConfigOrEnvIsSet()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection().Build();
        var provider = DatabaseConfigurationHelper.GetDatabaseProvider(config);
        Assert.Equal("SqlServer", provider);
    }

    [Fact]
    public void GetDatabaseProvider_EnvironmentVariable_Overrides_AppsettingsJson()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["Database:Provider"] = "SqlServer"
        }).Build();

        var originalEnv = Environment.GetEnvironmentVariable("DATABASE_PROVIDER");
        try
        {
            Environment.SetEnvironmentVariable("DATABASE_PROVIDER", "PostgreSQL");
            var provider = DatabaseConfigurationHelper.GetDatabaseProvider(config);
            Assert.Equal("PostgreSQL", provider);
        }
        finally
        {
            Environment.SetEnvironmentVariable("DATABASE_PROVIDER", originalEnv);
        }
    }

    [Fact]
    public void GetDatabaseProvider_ThrowsInvalidOperationException_OnUnknownProvider()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["Database:Provider"] = "Oracle"
        }).Build();

        var ex = Assert.Throws<InvalidOperationException>(() => DatabaseConfigurationHelper.GetDatabaseProvider(config));
        Assert.Contains("Unsupported database provider 'Oracle'", ex.Message);
    }

    [Theory]
    [InlineData("SqlServer", "SqlServer")]
    [InlineData("mssql", "SqlServer")]
    [InlineData("PostgreSQL", "PostgreSQL")]
    [InlineData("postgres", "PostgreSQL")]
    [InlineData("npgsql", "PostgreSQL")]
    [InlineData("  PostgreSQL  ", "PostgreSQL")]
    public void GetDatabaseProvider_NormalizesKnownAliasesCaseInsensitively(string input, string expected)
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["Database:Provider"] = input
        }).Build();

        var provider = DatabaseConfigurationHelper.GetDatabaseProvider(config);
        Assert.Equal(expected, provider);
    }

    [Fact]
    public void SqlServer_And_PostgreSQL_BothConfigureTenantFiltersAndCompositeKeys()
    {
        var sqlOptions = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var sqlDb = new FamilyRecipesContext(sqlOptions, new TenantContext(new HttpContextAccessor()));

        var pgOptions = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseNpgsql("Host=localhost;Database=ModelOnly;Username=postgres;Password=postgres")
            .Options;
        using var pgDb = new FamilyRecipesContext(pgOptions, new TenantContext(new HttpContextAccessor()));

        var sqlDish = sqlDb.Model.FindEntityType(typeof(Dish))!;
        var pgDish = pgDb.Model.FindEntityType(typeof(Dish))!;

        Assert.NotEmpty(sqlDish.GetDeclaredQueryFilters());
        Assert.NotEmpty(pgDish.GetDeclaredQueryFilters());

        Assert.Contains(sqlDish.GetKeys(), k => k.Properties.Select(p => p.Name).SequenceEqual(new[] { "Id", "HouseholdId" }) && !k.IsPrimaryKey());
        Assert.Contains(pgDish.GetKeys(), k => k.Properties.Select(p => p.Name).SequenceEqual(new[] { "Id", "HouseholdId" }) && !k.IsPrimaryKey());
    }

    [Fact]
    public void GetConnectionString_EmptyStringInJson_DoesNotBlockFallback()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["ConnectionStrings:FamilyRecipes"] = "",
            ["CONNECTIONSTRING_FAMILYRECIPES"] = "Server=localhost;Database=FallbackDb;Trusted_Connection=True;"
        }).Build();

        var connStr = DatabaseConfigurationHelper.GetConnectionString(config);
        Assert.Equal("Server=localhost;Database=FallbackDb;Trusted_Connection=True;", connStr);
    }

    [Fact]
    public void GetConnectionString_SupportsRenderEnvironmentVariable()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection().Build();

        var originalEnv = Environment.GetEnvironmentVariable("ConnectionStrings__FamilyRecipes");
        try
        {
            Environment.SetEnvironmentVariable("ConnectionStrings__FamilyRecipes", "Host=neon.tech;Database=renderdb;");
            var connStr = DatabaseConfigurationHelper.GetConnectionString(config);
            Assert.Equal("Host=neon.tech;Database=renderdb;", connStr);
        }
        finally
        {
            Environment.SetEnvironmentVariable("ConnectionStrings__FamilyRecipes", originalEnv);
        }
    }

    [Fact]
    public void ModelCacheKeyFactory_ProducesDifferentKeysForDifferentProviders()
    {
        var sqlOptions = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var sqlDb = new FamilyRecipesContext(sqlOptions, new TenantContext(new HttpContextAccessor()));

        var pgOptions = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseNpgsql("Host=localhost;Database=ModelOnly;Username=postgres;Password=postgres")
            .Options;
        using var pgDb = new FamilyRecipesContext(pgOptions, new TenantContext(new HttpContextAccessor()));

        var factory = new FamilyRecipesModelCacheKeyFactory();
        var sqlKey = factory.Create(sqlDb, false);
        var pgKey = factory.Create(pgDb, false);

        Assert.NotEqual(sqlKey, pgKey);

        var sqlComputedSql = sqlDb.Model.FindEntityType(typeof(PlanningShoppingListItem))!
            .FindProperty(nameof(PlanningShoppingListItem.PurchaseQuantity))!
            .GetComputedColumnSql();

        var pgComputedSql = pgDb.Model.FindEntityType(typeof(PlanningShoppingListItem))!
            .FindProperty(nameof(PlanningShoppingListItem.PurchaseQuantity))!
            .GetComputedColumnSql();

        Assert.Contains("CONVERT(decimal(12,3),0)", sqlComputedSql);
        Assert.Contains("CAST(0 AS decimal(12,3))", pgComputedSql);
    }

    [Fact]
    public async Task Health_Endpoint_Is_Accessible_Without_Authentication()
    {
        using var factory = new TestApiHost.Factory("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True");
        using var client = factory.CreateClient();
        var response = await client.GetAsync("/health");
        Assert.Equal(System.Net.HttpStatusCode.OK, response.StatusCode);
        var content = await response.Content.ReadAsStringAsync();
        Assert.Contains("healthy", content);
        Assert.DoesNotContain("Password", content, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("Server=", content, StringComparison.OrdinalIgnoreCase);
    }
}

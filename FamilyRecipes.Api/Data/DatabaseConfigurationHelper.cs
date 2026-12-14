using Microsoft.Extensions.Configuration;

namespace FamilyRecipes.Api.Data;

public static class DatabaseConfigurationHelper
{
    public static string GetDatabaseProvider(IConfiguration configuration)
    {
        var rawProvider = Environment.GetEnvironmentVariable("DATABASE_PROVIDER")
                          ?? configuration["DATABASE_PROVIDER"]
                          ?? configuration["Database:Provider"];

        if (string.IsNullOrWhiteSpace(rawProvider))
            return "SqlServer";

        var provider = rawProvider.Trim();

        if (string.Equals(provider, "SqlServer", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(provider, "Mssql", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(provider, "Sql", StringComparison.OrdinalIgnoreCase))
        {
            return "SqlServer";
        }

        if (string.Equals(provider, "PostgreSQL", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(provider, "Postgres", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(provider, "Npgsql", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(provider, "pg", StringComparison.OrdinalIgnoreCase))
        {
            return "PostgreSQL";
        }

        throw new InvalidOperationException($"Unsupported database provider '{provider}'. Supported providers are 'SqlServer' and 'PostgreSQL'.");
    }

    public static string? GetConnectionString(IConfiguration configuration)
    {
        var candidates = new[]
        {
            Environment.GetEnvironmentVariable("CONNECTIONSTRING_FAMILYRECIPES"),
            Environment.GetEnvironmentVariable("ConnectionStrings__FamilyRecipes"),
            configuration["CONNECTIONSTRING_FAMILYRECIPES"],
            configuration["ConnectionStrings:FamilyRecipes"],
            configuration.GetConnectionString("FamilyRecipes")
        };

        foreach (var candidate in candidates)
        {
            if (!string.IsNullOrWhiteSpace(candidate))
            {
                return candidate.Trim();
            }
        }

        return null;
    }
}

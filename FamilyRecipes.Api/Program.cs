using FamilyRecipes.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using Microsoft.Data.SqlClient;
using System.Net.Sockets;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.Builder;

var builder = WebApplication.CreateBuilder(args);

// Configure HTTP port listening for Render / container hosting
var portVar = builder.Configuration["PORT"] ?? Environment.GetEnvironmentVariable("PORT");
if (!string.IsNullOrWhiteSpace(portVar) && int.TryParse(portVar, out var port))
{
    builder.WebHost.UseUrls($"http://0.0.0.0:{port}");
}

var configuredSigningKey = builder.Configuration["Auth:SigningKey"];
const string developmentSigningKey = "development-only-change-this-signing-key-32-chars";
if (!builder.Environment.IsDevelopment() && !builder.Environment.IsEnvironment("Testing") && (string.IsNullOrWhiteSpace(configuredSigningKey) || configuredSigningKey == developmentSigningKey || Encoding.UTF8.GetByteCount(configuredSigningKey) < 32))
    throw new InvalidOperationException("Production requires Auth:SigningKey with at least 32 bytes from a secret store.");

builder.Services.AddControllers();
builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<TenantContext>();
builder.Services.AddScoped<RequireActiveHouseholdFilter>();
builder.Services.AddScoped<MenuGenerationService>();
builder.Services.AddScoped<MenuRuleProvider>();
builder.Services.AddScoped<AuthService>();
builder.Services.AddSingleton<WorkbookImportParser>();
builder.Services.AddScoped<ExcelWorkbookImportService>();
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer(options =>
{
    options.MapInboundClaims = false;
    var key = configuredSigningKey ?? developmentSigningKey;
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(key)),
        ValidateIssuer = false,
        ValidateAudience = false,
        ValidateLifetime = true,
        ClockSkew = TimeSpan.FromSeconds(30)
    };
});
builder.Services.AddAuthorization(options => options.FallbackPolicy = new Microsoft.AspNetCore.Authorization.AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build());
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.AddSecurityDefinition("Bearer", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.Http,
        Scheme = "Bearer",
        BearerFormat = "JWT",
        In = Microsoft.OpenApi.Models.ParameterLocation.Header,
        Description = "Введите JWT токен (accessToken) в формате: Bearer {token}"
    });
    options.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

builder.Services.AddDbContext<FamilyRecipesContext>((serviceProvider, options) =>
{
    var config = serviceProvider.GetRequiredService<IConfiguration>();
    var provider = DatabaseConfigurationHelper.GetDatabaseProvider(config);
    var connStr = DatabaseConfigurationHelper.GetConnectionString(config);

    if (!string.IsNullOrWhiteSpace(connStr))
    {
        if (provider == "PostgreSQL")
        {
            options.UseNpgsql(connStr);
        }
        else
        {
            options.UseSqlServer(connStr);
        }
    }
});

builder.Services.AddCors(options => options.AddDefaultPolicy(policy => policy
    .AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();

var isTestEnvironment = app.Environment.IsEnvironment("Testing") || !string.IsNullOrEmpty(Environment.GetEnvironmentVariable("ASPNETCORE_TEST"));

if (!isTestEnvironment)
{
    await using (var scope = app.Services.CreateAsyncScope())
    {
        var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();
        var configuration = scope.ServiceProvider.GetRequiredService<IConfiguration>();
        var connectionString = DatabaseConfigurationHelper.GetConnectionString(configuration);

        if (string.IsNullOrWhiteSpace(connectionString))
        {
            logger.LogCritical("CRITICAL: Connection string 'FamilyRecipes' (or 'ConnectionStrings__FamilyRecipes' / 'CONNECTIONSTRING_FAMILYRECIPES') is not configured or is empty.");
            throw new InvalidOperationException("Connection string 'FamilyRecipes' is missing or empty.");
        }

        var db = scope.ServiceProvider.GetRequiredService<FamilyRecipesContext>();
        var providerName = db.Database.IsNpgsql() ? "PostgreSQL" : "SQL Server";
        var databaseAvailable = false;
        const int databaseConnectAttempts = 30;
        string? lastDiagnosticReason = null;

        for (var attempt = 1; attempt <= databaseConnectAttempts; attempt++)
        {
            try
            {
                var conn = db.Database.GetDbConnection();
                await conn.OpenAsync();
                await conn.CloseAsync();
                databaseAvailable = true;
            }
            catch (Exception ex)
            {
                databaseAvailable = false;
                var (category, message) = ClassifyDatabaseException(ex);
                lastDiagnosticReason = $"[{category}] {message}";
                logger.LogWarning(
                    "{ProviderName} is not ready yet (attempt {Attempt}/{MaxAttempts}). Reason: [{Category}] {Message}",
                    providerName, attempt, databaseConnectAttempts, category, message);
            }

            if (databaseAvailable) break;
            if (attempt < databaseConnectAttempts) await Task.Delay(TimeSpan.FromSeconds(2));
        }

        if (!databaseAvailable)
        {
            logger.LogCritical(
                "CRITICAL: FamilyRecipes {ProviderName} database is unavailable after {Attempts} attempts. Last error: {LastError}",
                providerName, databaseConnectAttempts, lastDiagnosticReason ?? "Unknown connection failure");
            throw new InvalidOperationException($"FamilyRecipes {providerName} database is unavailable. Last error: {lastDiagnosticReason}");
        }

        try
        {
            int schemaReady;
            if (db.Database.IsNpgsql())
            {
                schemaReady = await db.Database.SqlQuery<int>($"""
                    SELECT CASE WHEN
                        EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = current_schema() AND LOWER(table_name) = 'sourceimportbatches' AND LOWER(column_name) = 'householdid') AND
                        EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = current_schema() AND LOWER(table_name) = 'menuentries' AND LOWER(column_name) = 'householdid') AND
                        EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = current_schema() AND LOWER(table_name) = 'shoppingitems' AND LOWER(column_name) = 'householdid') AND
                        EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = current_schema() AND LOWER(table_name) = 'dishingredients' AND LOWER(column_name) = 'householdid') AND
                        EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = current_schema() AND LOWER(table_name) = 'appsettings' AND LOWER(column_name) = 'householdid') AND
                        EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = current_schema() AND LOWER(table_name) = 'householdmenugenerationrules')
                    THEN 1 ELSE 0 END AS "Value"
                    """).SingleAsync();
            }
            else
            {
                schemaReady = await db.Database.SqlQuery<int>($"SELECT CASE WHEN COL_LENGTH(N'dbo.SourceImportBatches',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.MenuEntries',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.ShoppingItems',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.DishIngredients',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.AppSettings',N'HouseholdId') IS NOT NULL AND OBJECT_ID(N'dbo.HouseholdMenuGenerationRules',N'U') IS NOT NULL THEN 1 ELSE 0 END AS [Value]").SingleAsync();
            }

            if (schemaReady != 1)
            {
                logger.LogCritical("CRITICAL: Database schema is not ready for tenant isolation. Missing required tenant columns (HouseholdId) or HouseholdMenuGenerationRules table. Apply migrations 007-009 before starting the API.");
                throw new InvalidOperationException("Database schema is not ready for tenant isolation. Apply the reviewed SQL migrations before starting the API.");
            }
            await FamilyRecipes.Api.Services.DishCatalogSeeder.SeedAsync(db);
        }
        catch (Exception ex) when (ex is not InvalidOperationException)
        {
            logger.LogCritical(ex, "CRITICAL: An unexpected error occurred while connecting to the database or verifying schema readiness.");
            throw;
        }
    }
}

app.UseForwardedHeaders(new Microsoft.AspNetCore.Builder.ForwardedHeadersOptions
{
    ForwardedHeaders = Microsoft.AspNetCore.HttpOverrides.ForwardedHeaders.XForwardedFor | Microsoft.AspNetCore.HttpOverrides.ForwardedHeaders.XForwardedProto
});

app.UseExceptionHandler(error => error.Run(async context =>
{
    var exception = context.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>()?.Error;
    context.RequestServices.GetRequiredService<ILoggerFactory>().CreateLogger("ApiExceptionHandler")
        .LogError(exception, "Unhandled API request failed at {RequestPath}", context.Request.Path);
    context.Response.StatusCode = StatusCodes.Status500InternalServerError;
    context.Response.ContentType = "application/problem+json";
    await context.Response.WriteAsJsonAsync(new { title = "Внутренняя ошибка сервера", status = 500 });
}));

if (!app.Environment.IsDevelopment()) app.UseHttpsRedirection();

var recipeImageRoot = new[]
{
    Path.Combine(builder.Environment.ContentRootPath, "wwwroot"),
    Path.Combine(builder.Environment.ContentRootPath, "FamilyRecipes.Api", "wwwroot"),
    Path.GetFullPath(Path.Combine(builder.Environment.ContentRootPath, "..", "..", "..", "..", "FamilyRecipes.Api", "wwwroot"))
}.FirstOrDefault(Directory.Exists) ?? throw new DirectoryNotFoundException("Не найдена папка FamilyRecipes.Api/wwwroot.");

app.UseStaticFiles(new StaticFileOptions { FileProvider = new PhysicalFileProvider(recipeImageRoot) });
app.UseCors();
if (app.Environment.IsDevelopment()) { app.UseSwagger(); app.UseSwaggerUI(); }
app.UseAuthentication();
app.UseAuthorization();
app.MapGet("/health", () => Results.Ok(new { status = "healthy", timestamp = DateTime.UtcNow })).AllowAnonymous();
app.MapControllers();
app.Run();

static (string Category, string Message) ClassifyDatabaseException(Exception ex)
{
    if (ex is SqlException sqlEx)
    {
        switch (sqlEx.Number)
        {
            case 18456:
                return ("AuthenticationFailed", "SQL Server login failed. Invalid username or password.");
            case 4060:
                return ("DatabaseNotFound", "Specified database cannot be opened or does not exist on SQL Server.");
            case -1:
            case -2:
            case 26:
            case 53:
            case 10060:
            case 10061:
                return ("HostUnreachable", "SQL Server host is unreachable, connection timed out, or port 1433 is closed.");
            case 20:
                return ("TlsCertificateError", "Encryption or SSL/TLS certificate validation failed when connecting to SQL Server.");
            default:
                if (sqlEx.Message.Contains("certificate", StringComparison.OrdinalIgnoreCase) ||
                    sqlEx.Message.Contains("SSL", StringComparison.OrdinalIgnoreCase) ||
                    sqlEx.Message.Contains("trust", StringComparison.OrdinalIgnoreCase))
                {
                    return ("TlsCertificateError", "Encryption or SSL/TLS certificate validation failed.");
                }
                if (sqlEx.Message.Contains("login failed", StringComparison.OrdinalIgnoreCase))
                {
                    return ("AuthenticationFailed", "SQL Server login failed.");
                }
                return ("SqlError", $"SQL Exception (Number {sqlEx.Number}): {SanitizeMessage(sqlEx.Message)}");
        }
    }

    if (ex is Npgsql.NpgsqlException || ex.GetType().Name.Contains("Npgsql", StringComparison.OrdinalIgnoreCase) || ex.GetType().Name.Contains("Postgres", StringComparison.OrdinalIgnoreCase))
    {
        var state = ex.GetType().GetProperty("SqlState")?.GetValue(ex)?.ToString();
        if (state is not null)
        {
            switch (state)
            {
                case "28P01":
                case "28000":
                    return ("AuthenticationFailed", "PostgreSQL login failed. Invalid username or password.");
                case "3D000":
                    return ("DatabaseNotFound", "Specified database does not exist on PostgreSQL server.");
                case "08000":
                case "08003":
                case "08006":
                case "08001":
                case "08004":
                    return ("HostUnreachable", "PostgreSQL host is unreachable or connection timed out.");
            }
        }
        if (ex.Message.Contains("password authentication failed", StringComparison.OrdinalIgnoreCase))
            return ("AuthenticationFailed", "PostgreSQL login failed. Invalid username or password.");
        if (ex.Message.Contains("database", StringComparison.OrdinalIgnoreCase) && ex.Message.Contains("does not exist", StringComparison.OrdinalIgnoreCase))
            return ("DatabaseNotFound", "Specified database does not exist on PostgreSQL server.");
        if (ex.Message.Contains("SSL", StringComparison.OrdinalIgnoreCase) || ex.Message.Contains("certificate", StringComparison.OrdinalIgnoreCase) || ex.Message.Contains("TLSError", StringComparison.OrdinalIgnoreCase))
            return ("TlsCertificateError", "Encryption or SSL/TLS certificate validation failed when connecting to PostgreSQL.");

        return ("PostgresError", $"PostgreSQL Exception: {SanitizeMessage(ex.Message)}");
    }

    if (ex is SocketException or TimeoutException)
    {
        return ("HostUnreachable", "Network error or timeout when connecting to database host.");
    }

    return (ex.GetType().Name, SanitizeMessage(ex.Message));
}

static string SanitizeMessage(string rawMessage)
{
    if (string.IsNullOrWhiteSpace(rawMessage)) return "No detail available.";
    var sanitized = System.Text.RegularExpressions.Regex.Replace(
        rawMessage,
        @"(Password|Pwd|Secret)\s*=\s*[^;]+",
        "$1=*****",
        System.Text.RegularExpressions.RegexOptions.IgnoreCase);
    return sanitized;
}

public partial class Program { }

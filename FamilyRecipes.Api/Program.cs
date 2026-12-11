using FamilyRecipes.Api.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;

var builder = WebApplication.CreateBuilder(args);
var configuredSigningKey = builder.Configuration["Auth:SigningKey"];
const string developmentSigningKey = "development-only-change-this-signing-key-32-chars";
if (!builder.Environment.IsDevelopment() && (string.IsNullOrWhiteSpace(configuredSigningKey) || configuredSigningKey == developmentSigningKey || Encoding.UTF8.GetByteCount(configuredSigningKey) < 32))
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
builder.Services.AddDbContext<FamilyRecipesContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("FamilyRecipes")));
builder.Services.AddCors(options => options.AddDefaultPolicy(policy => policy
    .AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));
var app = builder.Build();
await using (var scope = app.Services.CreateAsyncScope())
{
    var db = scope.ServiceProvider.GetRequiredService<FamilyRecipesContext>();
    var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();
    var databaseAvailable = false;
    const int databaseConnectAttempts = 30;
    for (var attempt = 1; attempt <= databaseConnectAttempts; attempt++)
    {
        try
        {
            databaseAvailable = await db.Database.CanConnectAsync();
        }
        catch (Exception ex)
        {
            logger.LogWarning("SQL Server is not ready yet (attempt {Attempt}/{MaxAttempts}, {ErrorType}).", attempt, databaseConnectAttempts, ex.GetType().Name);
        }
        if (databaseAvailable) break;
        if (attempt < databaseConnectAttempts) await Task.Delay(TimeSpan.FromSeconds(2));
    }
    if (!databaseAvailable)
    {
        logger.LogCritical("CRITICAL: FamilyRecipes SQL Server database is unavailable after {Attempts} attempts.", databaseConnectAttempts);
        throw new InvalidOperationException("FamilyRecipes SQL Server database is unavailable.");
    }
    try
    {
        var schemaReady = await db.Database.SqlQuery<int>($"SELECT CASE WHEN COL_LENGTH(N'dbo.SourceImportBatches',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.MenuEntries',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.ShoppingItems',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.DishIngredients',N'HouseholdId') IS NOT NULL AND COL_LENGTH(N'dbo.AppSettings',N'HouseholdId') IS NOT NULL AND OBJECT_ID(N'dbo.HouseholdMenuGenerationRules',N'U') IS NOT NULL THEN 1 ELSE 0 END AS [Value]").SingleAsync();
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
app.UseExceptionHandler(error => error.Run(async context =>
{
    var exception=context.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>()?.Error;
    context.RequestServices.GetRequiredService<ILoggerFactory>().CreateLogger("ApiExceptionHandler")
        .LogError(exception,"Unhandled API request failed at {RequestPath}",context.Request.Path);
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
app.MapControllers();
app.Run();

public partial class Program { }

using System.IdentityModel.Tokens.Jwt;
using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Net.Http.Headers;
using System.Security.Claims;
using System.Text;
using System.Text.Json;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using Xunit;

namespace FamilyRecipes.Api.Tests;

[Collection(TenantPreferencesSqlCollection.Name)]
public sealed class ExcelImportHttpTests
{
    private const string SigningKey="test-only-familyrecipes-key-which-is-at-least-32-bytes-long";

    [Fact]
    public async Task Excel_import_is_authenticated_tenant_scoped_and_idempotent_across_two_households()
    {
        await SqlTestDatabase.EnsureSyntheticDishCategoryAsync("Salads","Салаты");
        var a=await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        var b=await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic B");
        using var factory=new TestApiFactory(SqlTestDatabase.GetRequiredConnectionString());
        using var anonymous=factory.CreateClient();
        Assert.Equal(HttpStatusCode.Unauthorized,(await anonymous.GetAsync("/api/imports")).StatusCode);

        using var clientA=Authenticated(factory,a.UserId,a.HouseholdId);
        using var clientB=Authenticated(factory,b.UserId,b.HouseholdId);
        Assert.Equal(HttpStatusCode.OK,(await clientA.GetAsync("/api/imports")).StatusCode);
        Assert.Equal(HttpStatusCode.OK,(await clientB.GetAsync("/api/imports")).StatusCode);

        var bytes=TestWorkbook.Create();
        var firstA=await Upload(clientA,"release-http-fixture.xlsx",bytes,b.HouseholdId);
        Assert.True(firstA.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK,$"Import A failed: {(int)firstA.StatusCode} {await firstA.Content.ReadAsStringAsync()}");
        var batchA=await firstA.Content.ReadFromJsonAsync<WorkbookImportResult>();
        Assert.NotNull(batchA);

        var firstB=await Upload(clientB,"release-http-fixture.xlsx",bytes,a.HouseholdId);
        Assert.True(firstB.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK,$"Import B failed: {(int)firstB.StatusCode} {await firstB.Content.ReadAsStringAsync()}");
        var batchB=await firstB.Content.ReadFromJsonAsync<WorkbookImportResult>();
        Assert.NotNull(batchB);
        Assert.NotEqual(batchA.BatchId,batchB.BatchId);

        var againA=await Upload(clientA,"release-http-fixture.xlsx",bytes,b.HouseholdId);
        var duplicateA=await againA.Content.ReadFromJsonAsync<WorkbookImportResult>();
        Assert.Equal(HttpStatusCode.OK,againA.StatusCode);
        Assert.Equal(batchA.BatchId,duplicateA!.BatchId);
        Assert.True(duplicateA.AlreadyImported);

        var againB=await Upload(clientB,"release-http-fixture.xlsx",bytes,a.HouseholdId);
        var duplicateB=await againB.Content.ReadFromJsonAsync<WorkbookImportResult>();
        Assert.Equal(HttpStatusCode.OK,againB.StatusCode);
        Assert.Equal(batchB.BatchId,duplicateB!.BatchId);
        Assert.True(duplicateB.AlreadyImported);

        Assert.Equal(HttpStatusCode.NotFound,(await clientB.GetAsync($"/api/imports/{batchA.BatchId}")).StatusCode);
        using var forgedTenant=Authenticated(factory,b.UserId,a.HouseholdId);
        Assert.Equal(HttpStatusCode.Forbidden,(await forgedTenant.GetAsync("/api/imports")).StatusCode);

        var owners=await ReadBatchHouseholdsAsync(batchA.BatchId,batchB.BatchId);
        Assert.Equal(a.HouseholdId,owners[batchA.BatchId]);
        Assert.Equal(b.HouseholdId,owners[batchB.BatchId]);
    }

    [Fact]
    public async Task Simultaneous_duplicate_uploads_create_one_batch()
    {
        await SqlTestDatabase.EnsureSyntheticDishCategoryAsync("Salads","Салаты");
        var a=await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        using var factory=new TestApiFactory(SqlTestDatabase.GetRequiredConnectionString());
        using var first=factory.CreateClient();
        using var second=factory.CreateClient();
        first.DefaultRequestHeaders.Authorization=new AuthenticationHeaderValue("Bearer",Token(a.UserId,a.HouseholdId));
        second.DefaultRequestHeaders.Authorization=new AuthenticationHeaderValue("Bearer",Token(a.UserId,a.HouseholdId));
        var bytes=TestWorkbook.Create();
        var responses=await Task.WhenAll(Upload(first,"release-race-fixture.xlsx",bytes),Upload(second,"release-race-fixture.xlsx",bytes));
        Assert.All(responses,x=>Assert.True(x.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK,$"Concurrent import failed: {(int)x.StatusCode} {x.Content.ReadAsStringAsync().GetAwaiter().GetResult()}"));
        var results=await Task.WhenAll(responses.Select(x=>x.Content.ReadFromJsonAsync<WorkbookImportResult>()));
        Assert.NotNull(results[0]);Assert.NotNull(results[1]);
        Assert.Equal(results[0]!.BatchId,results[1]!.BatchId);
    }

    [Fact]
    public async Task Household_preferences_and_menu_rules_are_isolated_between_A_and_B()
    {
        var a=await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        var b=await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic B");
        using var factory=new TestApiFactory(SqlTestDatabase.GetRequiredConnectionString());
        using var clientA=Authenticated(factory,a.UserId,a.HouseholdId);
        using var clientB=Authenticated(factory,b.UserId,b.HouseholdId);

        var uniqueKey="release-household-setting-"+Guid.NewGuid().ToString("N");
        var rulesBeforeA=await clientA.GetFromJsonAsync<List<RuleResponse>>("/api/menu/rules");
        var rulesBeforeB=await clientB.GetFromJsonAsync<List<RuleResponse>>("/api/menu/rules");
        var beforeA=Assert.Single(rulesBeforeA!,x=>x.Key=="Breakfast");
        var beforeB=Assert.Single(rulesBeforeB!,x=>x.Key=="Breakfast");
        try
        {
            Assert.Equal(HttpStatusCode.NoContent,(await clientA.PutAsJsonAsync($"/api/settings/{uniqueKey}","only-A")).StatusCode);
            var settingsA=await clientA.GetFromJsonAsync<Dictionary<string,string>>("/api/settings");
            var settingsB=await clientB.GetFromJsonAsync<Dictionary<string,string>>("/api/settings");
            Assert.Equal("only-A",settingsA![uniqueKey]);
            Assert.False(settingsB!.ContainsKey(uniqueKey));

            var update=new {PreparationDurationDays=29,MaxMonthlyOccurrences=29,IsActive=true};
            Assert.Equal(HttpStatusCode.NoContent,(await clientA.PutAsJsonAsync($"/api/menu/rules/{beforeA.MealTypeId}",update)).StatusCode);
            var rulesAfterA=await clientA.GetFromJsonAsync<List<RuleResponse>>("/api/menu/rules");
            var rulesAfterB=await clientB.GetFromJsonAsync<List<RuleResponse>>("/api/menu/rules");
            var afterA=Assert.Single(rulesAfterA!,x=>x.Key=="Breakfast");
            var afterB=Assert.Single(rulesAfterB!,x=>x.Key=="Breakfast");
            Assert.Equal(29,afterA.PreparationDurationDays);
            Assert.True(afterA.IsHouseholdOverride);
            Assert.Equal(beforeB.PreparationDurationDays,afterB.PreparationDurationDays);
            Assert.Equal(beforeB.MaxMonthlyOccurrences,afterB.MaxMonthlyOccurrences);
            Assert.False(afterB.IsHouseholdOverride);
        }
        finally
        {
            if(beforeA.IsHouseholdOverride)
                await clientA.PutAsJsonAsync($"/api/menu/rules/{beforeA.MealTypeId}",new {PreparationDurationDays=beforeA.PreparationDurationDays,MaxMonthlyOccurrences=beforeA.MaxMonthlyOccurrences,IsActive=beforeA.IsActive});
            else
                await DeleteSyntheticRuleOverrideAsync(a.HouseholdId,beforeA.MealTypeId);
            await DeleteSyntheticSettingAsync(a.HouseholdId,uniqueKey);
        }
    }

    [Fact]
    public async Task Database_error_during_import_rolls_back_batch_and_all_children()
    {
        await SqlTestDatabase.EnsureSyntheticDishCategoryAsync("Salads","Салаты");
        var a=await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        const string filename="release-rollback-fixture.xlsx";
        await CreateRollbackTriggerAsync();
        try
        {
            using var factory=new TestApiFactory(SqlTestDatabase.GetRequiredConnectionString());
            using var client=Authenticated(factory,a.UserId,a.HouseholdId);
            var response=await Upload(client,filename,TestWorkbook.Create());
            Assert.Equal(HttpStatusCode.InternalServerError,response.StatusCode);
        }
        finally
        {
            await DropRollbackTriggerAsync();
        }
        var residue=await CountRollbackResidueAsync(filename,a.HouseholdId);
        Assert.Equal((0,0,0,0),residue);
    }

    private static HttpClient Authenticated(TestApiFactory factory,int userId,int householdId)
    {
        var client=factory.CreateClient();
        client.DefaultRequestHeaders.Authorization=new AuthenticationHeaderValue("Bearer",Token(userId,householdId));
        return client;
    }

    private static string Token(int userId,int householdId)
    {
        var key=new SymmetricSecurityKey(Encoding.UTF8.GetBytes(SigningKey));
        var token=new JwtSecurityToken(claims:[new Claim(JwtRegisteredClaimNames.Sub,userId.ToString()),new Claim("household_id",householdId.ToString())],expires:DateTime.UtcNow.AddMinutes(10),signingCredentials:new SigningCredentials(key,SecurityAlgorithms.HmacSha256));
        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    private static async Task<HttpResponseMessage> Upload(HttpClient client,string filename,byte[] bytes,int? spoofedHouseholdId=null)
    {
        using var form=new MultipartFormDataContent();
        if(spoofedHouseholdId is int value)form.Add(new StringContent(value.ToString()),"HouseholdId");
        var content=new ByteArrayContent(bytes);content.Headers.ContentType=new MediaTypeHeaderValue("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        form.Add(content,"file",filename);
        return await client.PostAsync("/api/imports/excel",form);
    }

    private static async Task<Dictionary<int,int>> ReadBatchHouseholdsAsync(int idA,int idB)
    {
        await using var connection=new Microsoft.Data.SqlClient.SqlConnection(SqlTestDatabase.GetRequiredConnectionString());
        await connection.OpenAsync();
        await using var command=new Microsoft.Data.SqlClient.SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; SELECT Id,HouseholdId FROM dbo.SourceImportBatches WHERE Id IN(@a,@b);",connection);
        command.Parameters.AddWithValue("@a",idA);command.Parameters.AddWithValue("@b",idB);
        await using var reader=await command.ExecuteReaderAsync();var result=new Dictionary<int,int>();
        while(await reader.ReadAsync())result[reader.GetInt32(0)]=reader.GetInt32(1);
        Assert.Equal(2,result.Count);return result;
    }

    private static async Task CreateRollbackTriggerAsync()
    {
        await using var connection=new Microsoft.Data.SqlClient.SqlConnection(SqlTestDatabase.GetRequiredConnectionString());await connection.OpenAsync();
        await using(var drop=new Microsoft.Data.SqlClient.SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; IF OBJECT_ID(N'dbo.TR_CodexImportRollback',N'TR') IS NOT NULL DROP TRIGGER dbo.TR_CodexImportRollback;",connection))await drop.ExecuteNonQueryAsync();
        await using var create=new Microsoft.Data.SqlClient.SqlCommand("CREATE TRIGGER dbo.TR_CodexImportRollback ON dbo.DishSourceCompositions AFTER INSERT AS BEGIN SET NOCOUNT ON; THROW 59991,'Synthetic rollback test failure.',1; END;",connection);
        await create.ExecuteNonQueryAsync();
    }

    private static async Task DropRollbackTriggerAsync()
    {
        await using var connection=new Microsoft.Data.SqlClient.SqlConnection(SqlTestDatabase.GetRequiredConnectionString());await connection.OpenAsync();
        await using var command=new Microsoft.Data.SqlClient.SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; IF OBJECT_ID(N'dbo.TR_CodexImportRollback',N'TR') IS NOT NULL DROP TRIGGER dbo.TR_CodexImportRollback;",connection);
        await command.ExecuteNonQueryAsync();
    }

    private static async Task<(int Batches,int Schedule,int Compositions,int Dishes)> CountRollbackResidueAsync(string filename,int householdId)
    {
        await using var connection=new Microsoft.Data.SqlClient.SqlConnection(SqlTestDatabase.GetRequiredConnectionString());await connection.OpenAsync();
        const string sql="IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; SELECT (SELECT COUNT(*) FROM dbo.SourceImportBatches WHERE HouseholdId=@hh AND SourceFile=@file),(SELECT COUNT(*) FROM dbo.ImportedMenuSchedule s JOIN dbo.SourceImportBatches b ON b.Id=s.BatchId WHERE b.HouseholdId=@hh AND b.SourceFile=@file),(SELECT COUNT(*) FROM dbo.DishSourceCompositions s JOIN dbo.SourceImportBatches b ON b.Id=s.BatchId WHERE b.HouseholdId=@hh AND b.SourceFile=@file),(SELECT COUNT(*) FROM dbo.Dishes WHERE HouseholdId=@hh AND Source=@file);";
        await using var command=new Microsoft.Data.SqlClient.SqlCommand(sql,connection);command.Parameters.AddWithValue("@hh",householdId);command.Parameters.AddWithValue("@file",filename);
        await using var reader=await command.ExecuteReaderAsync();Assert.True(await reader.ReadAsync());
        return(reader.GetInt32(0),reader.GetInt32(1),reader.GetInt32(2),reader.GetInt32(3));
    }

    private static async Task DeleteSyntheticRuleOverrideAsync(int householdId,int mealTypeId)
    {
        await using var connection=new Microsoft.Data.SqlClient.SqlConnection(SqlTestDatabase.GetRequiredConnectionString());await connection.OpenAsync();
        await using var command=new Microsoft.Data.SqlClient.SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; DELETE dbo.HouseholdMenuGenerationRules WHERE HouseholdId=@hh AND MealTypeId=@meal;",connection);
        command.Parameters.AddWithValue("@hh",householdId);command.Parameters.AddWithValue("@meal",mealTypeId);await command.ExecuteNonQueryAsync();
    }

    private static async Task DeleteSyntheticSettingAsync(int householdId,string key)
    {
        await using var connection=new Microsoft.Data.SqlClient.SqlConnection(SqlTestDatabase.GetRequiredConnectionString());await connection.OpenAsync();
        await using var command=new Microsoft.Data.SqlClient.SqlCommand("IF DB_NAME() <> 'FamilyRecipes_TenantTests_FK' THROW 59990,'SQL integration test connected to an unexpected database.',1; DELETE dbo.AppSettings WHERE HouseholdId=@hh AND [Key]=@key;",connection);
        command.Parameters.AddWithValue("@hh",householdId);command.Parameters.AddWithValue("@key",key);await command.ExecuteNonQueryAsync();
    }

    private sealed record RuleResponse(int MealTypeId,string Key,string Name,int PreparationDurationDays,int MaxMonthlyOccurrences,bool IsActive,bool IsHouseholdOverride);

    private sealed class TestApiFactory(string connection):WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(IWebHostBuilder builder)
        {
            builder.UseEnvironment("Development");
            builder.UseContentRoot(Path.GetFullPath(Path.Combine(AppContext.BaseDirectory,"..","..","..","..","FamilyRecipes.Api")));
            builder.ConfigureAppConfiguration((_,configuration)=>configuration.AddInMemoryCollection(new Dictionary<string,string?>
            {
                ["ConnectionStrings:FamilyRecipes"]=connection,
                ["Auth:SigningKey"]=SigningKey
            }));
            builder.ConfigureTestServices(services=>services.PostConfigure<JwtBearerOptions>(JwtBearerDefaults.AuthenticationScheme,options=>
                options.TokenValidationParameters.IssuerSigningKey=new SymmetricSecurityKey(Encoding.UTF8.GetBytes(SigningKey))));
        }
    }

    private static class TestWorkbook
    {
        private static string Esc(string value)=>System.Security.SecurityElement.Escape(value)??"";
        private static string Inline(string reference,string value)=>$"<c r=\"{reference}\" t=\"inlineStr\"><is><t>{Esc(value)}</t></is></c>";
        private static string Number(string reference,string value)=>$"<c r=\"{reference}\"><v>{value}</v></c>";
        private static string Formula(string reference,string formula,string cached)=>$"<c r=\"{reference}\"><f>{Esc(formula)}</f><v>{cached}</v></c>";
        private static string Sheet(params string[] rows)=>$"<?xml version=\"1.0\" encoding=\"UTF-8\"?><worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData>{string.Join("",rows)}</sheetData></worksheet>";
        private static string Row(int index,params string[] cells)=>$"<row r=\"{index}\">{string.Join("",cells)}</row>";
        private static void Add(ZipArchive archive,string path,string text)
        {
            var entry=archive.CreateEntry(path,CompressionLevel.Fastest);
            using var writer=new StreamWriter(entry.Open(),new UTF8Encoding(false));writer.Write(text);
        }

        public static byte[] Create()
        {
            using var output=new MemoryStream();using(var archive=new ZipArchive(output,ZipArchiveMode.Create,true))
            {
                Add(archive,"xl/workbook.xml","<?xml version=\"1.0\" encoding=\"UTF-8\"?><workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\"><sheets><sheet name=\"на месяц\" sheetId=\"1\" r:id=\"rId1\"/><sheet name=\"салаты\" sheetId=\"2\" r:id=\"rId2\"/><sheet name=\"список покупок\" sheetId=\"3\" r:id=\"rId3\"/><sheet name=\"спсиок по неделям\" sheetId=\"4\" r:id=\"rId4\"/></sheets></workbook>");
                Add(archive,"xl/_rels/workbook.xml.rels","<?xml version=\"1.0\" encoding=\"UTF-8\"?><Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"worksheet\" Target=\"worksheets/sheet1.xml\"/><Relationship Id=\"rId2\" Type=\"worksheet\" Target=\"worksheets/sheet2.xml\"/><Relationship Id=\"rId3\" Type=\"worksheet\" Target=\"worksheets/sheet3.xml\"/><Relationship Id=\"rId4\" Type=\"worksheet\" Target=\"worksheets/sheet4.xml\"/></Relationships>");
                Add(archive,"xl/worksheets/sheet1.xml",Sheet(Row(1,Inline("A1","Дата"),Inline("B1","День"),Inline("C1","Завтрак"),Inline("D1","Обед"),Inline("E1","Ужин"),Inline("F1","Салат")),Row(2,Number("A2","46236"),Inline("B2","Вс"),Inline("C2","Тестовый завтрак"),Inline("D2","Тестовый суп (разогрев)"),Inline("E2","Тестовый ужин"),Inline("F2","Тестовый салат"))));
                Add(archive,"xl/worksheets/sheet2.xml",Sheet(Row(1,Inline("A1","№"),Inline("B1","Название"),Inline("C1","Состав"),Inline("D1","Время")),Row(2,Inline("A2","1"),Inline("B2","Тестовый салат"),Inline("C2","Огурец, соль"),Inline("D2","5 мин"))));
                Add(archive,"xl/worksheets/sheet3.xml",Sheet(Row(1,Inline("A1","Категория"),Inline("B1","Продукт"),Inline("C1","Кол-во"),Inline("D1","Ед. изм."),Inline("E1","Цена"),Inline("F1","Сумма")),Row(2,Inline("A2","Овощи"),Inline("B2","Тестовый продукт"),Number("C2","2"),Inline("D2","кг"),Number("E2","10"),Number("F2","20")),Row(3,Inline("B3","Итого"),Formula("F3","SUM(F2:F2)","20"))));
                Add(archive,"xl/worksheets/sheet4.xml",Sheet(Row(1,Inline("A1","📅 НЕДЕЛЯ 1 (02.08–08.08)")),Row(5,Inline("A5","Тестовый продукт"),Inline("B5","2 кг"),Inline("C5","Проверка"))));
            }
            return output.ToArray();
        }
    }
}

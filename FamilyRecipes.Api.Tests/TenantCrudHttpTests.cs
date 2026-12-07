using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Xunit;

namespace FamilyRecipes.Api.Tests;

[Collection(TenantPreferencesSqlCollection.Name)]
public sealed class TenantCrudHttpTests
{
    [Fact]
    public async Task Tenant_crud_returns_401_403_and_hides_foreign_rows()
    {
        var a = await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        var b = await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic B");
        using var factory = new TestApiHost.Factory(SqlTestDatabase.GetRequiredConnectionString());
        using var anonymous = factory.CreateClient();
        using var clientA = TestApiHost.Authenticated(factory, a.UserId, a.HouseholdId);
        using var clientB = TestApiHost.Authenticated(factory, b.UserId, b.HouseholdId);
        using var forged = TestApiHost.Authenticated(factory, b.UserId, a.HouseholdId);

        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.GetAsync("/api/recipes")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.GetAsync("/api/shopping")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.GetAsync("/api/family-members")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.PostAsJsonAsync("/api/auth/login", new { email = "nobody@example.invalid", password = "wrong-password" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await forged.GetAsync("/api/recipes")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await forged.GetAsync("/api/family-members")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await clientA.GetAsync("/api/recipes")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await clientB.GetAsync("/api/shopping")).StatusCode);

        var marker = Guid.NewGuid().ToString("N");
        var recipeBody = new
        {
            name = "Tenant recipe " + marker,
            description = "isolation",
            categoryId = 1,
            cookMinutes = 12,
            servings = 2,
            difficulty = "Лёгкая",
            notes = "",
            ingredients = new[] { new { name = "Соль " + marker, quantity = 1m, unit = "г", note = "" } },
            steps = new[] { new { order = 1, instruction = "Смешать" } }
        };
        var createdRecipe = await clientA.PostAsJsonAsync("/api/recipes", recipeBody);
        Assert.Equal(HttpStatusCode.Created, createdRecipe.StatusCode);
        var recipeId = (await createdRecipe.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetInt32();
        Assert.Equal(HttpStatusCode.OK, (await clientA.GetAsync($"/api/recipes/{recipeId}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await clientB.GetAsync($"/api/recipes/{recipeId}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await clientB.DeleteAsync($"/api/recipes/{recipeId}")).StatusCode);

        using var listContent = new StringContent("\"Список " + marker + "\"", Encoding.UTF8, "application/json");
        var createdList = await clientA.PostAsync("/api/shopping", listContent);
        Assert.Equal(HttpStatusCode.OK, createdList.StatusCode);
        var listId = (await createdList.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetInt32();
        var added = await clientA.PostAsJsonAsync($"/api/shopping/{listId}/items", new { productName = "Молоко " + marker, quantity = 1m, unit = "л" });
        Assert.Equal(HttpStatusCode.OK, added.StatusCode);
        var itemId = (await added.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("items")[0].GetProperty("id").GetInt32();
        Assert.Equal(HttpStatusCode.NotFound, (await clientB.PostAsJsonAsync($"/api/shopping/{listId}/items", new { productName = "Чужой", quantity = 1m, unit = "шт." })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await clientB.PatchAsJsonAsync($"/api/shopping/items/{itemId}/bought", true)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await clientB.DeleteAsync($"/api/shopping/items/{itemId}")).StatusCode);

        var member = await clientA.PostAsJsonAsync("/api/family-members", new
        {
            name = "Участник " + marker,
            portions = new[]
            {
                new { mealType = "Breakfast", grams = 200m },
                new { mealType = "Lunch", grams = 350m },
                new { mealType = "Dinner", grams = 400m }
            }
        });
        Assert.Equal(HttpStatusCode.Created, member.StatusCode);
        var memberId = (await member.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetInt32();
        Assert.Equal(HttpStatusCode.NotFound, (await clientB.PatchAsJsonAsync($"/api/family-members/{memberId}/active", false)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await clientB.GetAsync($"/api/households/{a.HouseholdId}/members")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await clientB.PostAsJsonAsync($"/api/households/{a.HouseholdId}/invites", new { email = "intruder@example.invalid" })).StatusCode);

        var recipesA = await clientA.GetFromJsonAsync<List<NamedRow>>("/api/recipes");
        var recipesB = await clientB.GetFromJsonAsync<List<NamedRow>>("/api/recipes");
        Assert.Contains(recipesA!, x => x.Id == recipeId);
        Assert.DoesNotContain(recipesB!, x => x.Id == recipeId);
    }

    private sealed record NamedRow(int Id, string Name);
}

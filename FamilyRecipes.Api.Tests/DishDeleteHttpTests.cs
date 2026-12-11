using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Xunit;

namespace FamilyRecipes.Api.Tests;

[Collection(TenantPreferencesSqlCollection.Name)]
public sealed class DishDeleteHttpTests
{
    [Fact]
    public async Task Delete_dish_bulk_delete_and_clear_all_work_correctly_with_tenant_isolation()
    {
        var a = await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic A");
        var b = await SqlTestDatabase.GetSyntheticOwnerAsync("Synthetic B");
        using var factory = new TestApiHost.Factory(SqlTestDatabase.GetRequiredConnectionString());
        using var clientA = TestApiHost.Authenticated(factory, a.UserId, a.HouseholdId);
        using var clientB = TestApiHost.Authenticated(factory, b.UserId, b.HouseholdId);

        // Ensure category exists
        await SqlTestDatabase.EnsureSyntheticDishCategoryAsync("TestCategory", "Тестовая категория");
        var categories = await clientA.GetFromJsonAsync<List<CategoryRow>>("/api/dishes/categories");
        Assert.NotNull(categories);
        var catId = categories!.First().Id;

        // Create dish A1
        var dishInput = new
        {
            name = "Тестовое блюдо 1 " + Guid.NewGuid().ToString("N")[..6],
            categoryId = catId,
            description = "Описание",
            cookingTime = 15,
            defaultPortionGrams = 200m,
            cookingLossPercent = 10m,
            status = "NeedsCompletion",
            ingredients = new[] { new { name = "Картофель", quantity = 300m, unit = "г" } },
            steps = new[] { "Очистить картофель", "Сварить" }
        };

        var created = await clientA.PostAsJsonAsync("/api/dishes", dishInput);
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var dishId = (await created.Content.ReadFromJsonAsync<JsonElement?>())?.GetProperty("id").GetInt32() ?? 0;
        Assert.True(dishId > 0);

        // Client B tries to delete Client A's dish (should be 404 NotFound due to tenant isolation)
        var forbiddenDelete = await clientB.DeleteAsync($"/api/dishes/{dishId}");
        Assert.Equal(HttpStatusCode.NotFound, forbiddenDelete.StatusCode);

        // Client A deletes individual dish
        var deleteResp = await clientA.DeleteAsync($"/api/dishes/{dishId}");
        Assert.True(deleteResp.IsSuccessStatusCode);

        // Create two dishes for bulk delete test
        var d1 = await (await clientA.PostAsJsonAsync("/api/dishes", dishInput)).Content.ReadFromJsonAsync<JsonElement>();
        var d2 = await (await clientA.PostAsJsonAsync("/api/dishes", dishInput)).Content.ReadFromJsonAsync<JsonElement>();
        var id1 = d1.GetProperty("id").GetInt32();
        var id2 = d2.GetProperty("id").GetInt32();

        // Bulk delete
        var bulkResp = await clientA.PostAsJsonAsync("/api/dishes/bulk-delete", new { dishIds = new[] { id1, id2 } });
        Assert.Equal(HttpStatusCode.OK, bulkResp.StatusCode);
        var bulkResult = await bulkResp.Content.ReadFromJsonAsync<BulkResult>();
        Assert.NotNull(bulkResult);
        Assert.Equal(2, bulkResult!.Total);

        // Create dish for clear-all test
        await clientA.PostAsJsonAsync("/api/dishes", dishInput);

        // Clear all
        var clearResp = await clientA.PostAsJsonAsync("/api/dishes/clear-all", new { });
        Assert.Equal(HttpStatusCode.OK, clearResp.StatusCode);
        var clearResult = await clearResp.Content.ReadFromJsonAsync<BulkResult>();
        Assert.NotNull(clearResult);
        Assert.True(clearResult!.Total >= 1);
    }

    private sealed record CategoryRow(int Id, string Name);
    private sealed record BulkResult(int DeletedCount, int ArchivedCount, int Total);
}

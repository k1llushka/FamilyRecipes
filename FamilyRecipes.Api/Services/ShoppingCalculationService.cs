using FamilyRecipes.Api.Entities;

namespace FamilyRecipes.Api.Services;

/// <summary>
/// Turns "what the plan needs" into "what has to be bought".
///
/// Two things matter for correctness:
///  * ingredient quantities in <see cref="DishIngredient"/> describe the whole dish, while a menu
///    entry only consumes <c>PlannedServings * DefaultPortionGrams</c> grams of it, so the quantity
///    has to be scaled by <c>neededWeight / recipeWeight</c> instead of multiplied by servings;
///  * mass and volume are never mixed: a pantry row only offsets a need when a real conversion exists.
/// </summary>
public static class ShoppingCalculationService
{
    public static decimal QuantityToBuy(decimal required, decimal available)
    {
        if (required < 0 || available < 0) throw new ArgumentOutOfRangeException(nameof(required), "Количество не может быть отрицательным.");
        return Math.Max(0m, required - available);
    }

    /// <summary>Total weighable weight of a dish, in grams. Piece-based units are ignored.</summary>
    public static decimal RecipeWeightGrams(IEnumerable<DishIngredient> ingredients)
    {
        var total = 0m;
        foreach (var ingredient in ingredients)
        {
            var normalized = UnitConversionService.Normalize(ingredient.Quantity, ingredient.Unit);
            if (normalized.Unit is "г" or "мл") total += normalized.Quantity;
        }
        return total;
    }

    /// <summary>
    /// How much of the whole dish recipe is consumed by one menu entry.
    /// Falls back to 1 (ingredients are then treated as per standard portion).
    /// </summary>
    public static decimal PortionFactor(Dish dish, decimal plannedServings)
    {
        if (plannedServings <= 0) return 0m;
        var portionGrams = dish.DefaultPortionGrams ?? 0m;
        var recipeWeight = RecipeWeightGrams(dish.Ingredients);
        if (portionGrams <= 0 || recipeWeight <= 0) return plannedServings;
        var neededWeight = plannedServings * portionGrams;
        var factor = neededWeight / recipeWeight;
        // Guard against garbage recipe data producing absurd baskets.
        return factor is <= 0m or > 50m ? plannedServings : factor;
    }

    /// <summary>Required quantity of every ingredient for the selected menu entries.</summary>
    public static List<(int IngredientId, decimal Quantity, string Unit)> Needs(
        IEnumerable<(Dish Dish, decimal PlannedServings)> entries)
    {
        var totals = new Dictionary<(int, string), decimal>();
        foreach (var (dish, plannedServings) in entries)
        {
            var factor = PortionFactor(dish, plannedServings);
            if (factor <= 0) continue;
            foreach (var ingredient in dish.Ingredients)
            {
                var normalized = UnitConversionService.Normalize(ingredient.Quantity * factor, ingredient.Unit);
                var key = (ingredient.IngredientId, normalized.Unit);
                totals[key] = totals.GetValueOrDefault(key) + normalized.Quantity;
            }
        }
        return totals
            .Select(x => (x.Key.Item1, decimal.Round(x.Value, 3, MidpointRounding.AwayFromZero), x.Key.Item2))
            .ToList();
    }

    public static List<PlanningShoppingListItem> BuildItems(
        IEnumerable<(int IngredientId, decimal Quantity, string Unit)> needs,
        IReadOnlyCollection<PantryItem> pantry,
        IReadOnlyDictionary<int, CatalogIngredient> ingredients,
        DateOnly today)
    {
        var totals = needs
            .Select(x =>
            {
                var normalized = UnitConversionService.Normalize(x.Quantity, x.Unit);
                return (x.IngredientId, normalized.Unit, normalized.Quantity);
            })
            .GroupBy(x => (x.IngredientId, x.Unit))
            .Select(g => (
                g.Key.IngredientId,
                g.Key.Unit,
                Required: decimal.Round(g.Sum(x => x.Quantity), 3, MidpointRounding.AwayFromZero)))
            .ToList();

        return totals.Select(x =>
        {
            var availableRaw = pantry
                .Where(p => p.IngredientId == x.IngredientId && (p.ExpirationDate is null || p.ExpirationDate >= today))
                .Select(p => UnitConversionService.TryConvert(p.Quantity, p.Unit, x.Unit, out var converted) ? converted : 0m)
                .Sum();
            var available = decimal.Round(availableRaw, 3, MidpointRounding.AwayFromZero);
            var ingredient = ingredients.GetValueOrDefault(x.IngredientId);
            decimal? price = null;
            if (ingredient?.AveragePrice is decimal averagePrice && ingredient.PriceUnit is not null
                && UnitConversionService.TryConvert(QuantityToBuy(x.Required, available), x.Unit, ingredient.PriceUnit, out var pricedQuantity))
                price = decimal.Round(pricedQuantity * averagePrice, 2, MidpointRounding.AwayFromZero);
            return new PlanningShoppingListItem
            {
                IngredientId = x.IngredientId,
                RequiredQuantity = x.Required,
                AvailableQuantity = available,
                Unit = x.Unit,
                EstimatedPrice = price,
                IsAvailable = available >= x.Required
            };
        }).ToList();
    }
}

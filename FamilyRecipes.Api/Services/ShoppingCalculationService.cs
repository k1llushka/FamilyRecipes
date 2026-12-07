using FamilyRecipes.Api.Entities;

namespace FamilyRecipes.Api.Services;

public static class ShoppingCalculationService
{
    public static decimal QuantityToBuy(decimal required,decimal available){if(required<0||available<0)throw new ArgumentOutOfRangeException("Количество не может быть отрицательным.");return Math.Max(0m,required-available);}
    public static List<PlanningShoppingListItem> BuildItems(IEnumerable<(int IngredientId,decimal Quantity,string Unit)> needs,IReadOnlyCollection<PantryItem> pantry,IReadOnlyDictionary<int,CatalogIngredient> ingredients,DateOnly today)
    {
        var totals=needs.Select(x=>{var normalized=UnitConversionService.Normalize(x.Quantity,x.Unit);return( x.IngredientId,normalized.Unit,normalized.Quantity);})
            .GroupBy(x=>(x.IngredientId,x.Unit)).Select(g=>(g.Key.IngredientId,g.Key.Unit,Required:decimal.Round(g.Sum(x=>x.Quantity),3,MidpointRounding.AwayFromZero))).ToList();
        return totals.Select(x=>
        {
            var availableRaw=pantry.Where(p=>p.IngredientId==x.IngredientId&&(p.ExpirationDate==null||p.ExpirationDate>=today))
                .Select(p=>UnitConversionService.TryConvert(p.Quantity,p.Unit,x.Unit,out var converted)?converted:0m).Sum();
            var available=decimal.Round(availableRaw,3,MidpointRounding.AwayFromZero);
            var ingredient=ingredients[x.IngredientId];
            decimal? price=null;
            if(ingredient.AveragePrice.HasValue&&ingredient.PriceUnit is not null&&UnitConversionService.TryConvert(QuantityToBuy(x.Required,available),x.Unit,ingredient.PriceUnit,out var pricedQuantity))
                price=decimal.Round(pricedQuantity*ingredient.AveragePrice.Value,2,MidpointRounding.AwayFromZero);
            return new PlanningShoppingListItem{IngredientId=x.IngredientId,RequiredQuantity=x.Required,AvailableQuantity=available,Unit=x.Unit,EstimatedPrice=price,IsAvailable=available>=x.Required};
        }).ToList();
    }
}

using FamilyRecipes.Api.Services;
using Xunit;

namespace FamilyRecipes.Api.Tests;

public sealed class UnitConversionTests
{
    [Theory]
    [InlineData(2.5,"кг","г",2500)]
    [InlineData(500,"г","кг",0.5)]
    [InlineData(1.5,"л","мл",1500)]
    [InlineData(250,"мл","л",0.25)]
    public void Converts_only_within_supported_dimensions(decimal quantity,string from,string to,decimal expected)
    {
        Assert.True(UnitConversionService.TryConvert(quantity,from,to,out var actual));
        Assert.Equal(expected,actual);
    }

    [Theory]
    [InlineData("кг","л")]
    [InlineData("шт","г")]
    public void Does_not_convert_incompatible_or_unknown_units(string from,string to)
    {
        Assert.False(UnitConversionService.TryConvert(1,from,to,out _));
    }

    [Fact]
    public void Rejects_negative_quantity()
    {
        Assert.Throws<ArgumentOutOfRangeException>(()=>UnitConversionService.Normalize(-0.1m,"г"));
    }

    [Fact]
    public void Shopping_aggregates_units_subtracts_compatible_pantry_and_uses_price_unit()
    {
        var ingredients=new Dictionary<int,FamilyRecipes.Api.Entities.CatalogIngredient>
        {
            [1]=new(){Id=1,Name="Рис",DefaultUnit="г",AveragePrice=100,PriceUnit="кг"}
        };
        var needs=new[]{(1,500m,"г"),(1,0.3m,"кг")};
        var pantry=new[]{new FamilyRecipes.Api.Entities.PantryItem{IngredientId=1,Quantity=0.2m,Unit="кг"}};
        var row=ShoppingCalculationService.BuildItems(needs,pantry,ingredients,new DateOnly(2026,12,1)).Single();
        Assert.Equal(800m,row.RequiredQuantity);
        Assert.Equal(200m,row.AvailableQuantity);
        Assert.Equal(600m,ShoppingCalculationService.QuantityToBuy(row.RequiredQuantity,row.AvailableQuantity));
        Assert.Equal("г",row.Unit);
        Assert.Equal(60m,row.EstimatedPrice);
    }
}

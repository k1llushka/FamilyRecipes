namespace FamilyRecipes.Api.Services;

/// <summary>Safe conversions inside mass and volume dimensions. No mass-volume conversion is provided.</summary>
public static class UnitConversionService
{
    private static readonly Dictionary<string, (string Canonical, decimal Factor)> Units = new(StringComparer.OrdinalIgnoreCase)
    {
        ["г"]=("г",1m),["гр"]=("г",1m),["грамм"]=("г",1m),["грамма"]=("г",1m),["граммов"]=("г",1m),
        ["кг"]=("г",1000m),["килограмм"]=("г",1000m),["килограмма"]=("г",1000m),
        ["мл"]=("мл",1m),["миллилитр"]=("мл",1m),["миллилитра"]=("мл",1m),
        ["л"]=("мл",1000m),["литр"]=("мл",1000m),["литра"]=("мл",1000m)
    };

    public static bool TryConvert(decimal quantity,string from,string to,out decimal converted)
    {
        if(quantity<0) throw new ArgumentOutOfRangeException(nameof(quantity),"Количество не может быть отрицательным.");
        converted=0;
        if(string.IsNullOrWhiteSpace(from)||string.IsNullOrWhiteSpace(to)) return false;
        from=from.Trim();to=to.Trim();
        if(from.Equals(to,StringComparison.OrdinalIgnoreCase)){converted=quantity;return true;}
        if(!Units.TryGetValue(from,out var source)||!Units.TryGetValue(to,out var target)||source.Canonical!=target.Canonical)return false;
        converted=quantity*source.Factor/target.Factor;
        return true;
    }

    public static (string Unit,decimal Quantity) Normalize(decimal quantity,string unit)
    {
        if(quantity<0) throw new ArgumentOutOfRangeException(nameof(quantity),"Количество не может быть отрицательным.");
        unit=unit?.Trim()??"";
        if(Units.TryGetValue(unit,out var value))return(value.Canonical,quantity*value.Factor);
        return(unit,quantity);
    }
}

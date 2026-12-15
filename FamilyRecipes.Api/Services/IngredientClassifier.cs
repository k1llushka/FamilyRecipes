using System.Text.RegularExpressions;

namespace FamilyRecipes.Api.Services;

/// <summary>
/// Assigns a real household-facing ingredient category from the product name.
/// Rules are ordered from the most specific to the most generic group.
/// Returns <c>null</c> when nothing matches so callers can leave the category empty
/// instead of silently labelling everything as "Прочее".
/// </summary>
public static class IngredientClassifier
{
    public const string Meat = "Мясо и птица";
    public const string Fish = "Рыба";
    public const string Vegetables = "Овощи";
    public const string Fruit = "Фрукты";
    public const string Dairy = "Молочные продукты";
    public const string Grocery = "Бакалея";
    public const string Grains = "Крупы и макароны";
    public const string Spices = "Специи";
    public const string Bread = "Хлеб и выпечка";
    public const string Other = "Прочее";

    private static readonly (string Category, string[] Words)[] Rules =
    [
        (Meat, ["курица", "куриц", "куриное", "куриная", "куриный", "индейк", "говядин", "свинин", "баранин", "телятин", "фарш", "бекон", "ветчин", "колбас", "сосиск", "печен", "печён", "окорок", "грудк", "бедро", "голень", "крыл", "шейк", "рульк", "сало", "паштет", "мясо"]),
        (Fish, ["рыба", "рыбн", "лосос", "семг", "семг", "форел", "треск", "минтай", "сельд", "скумбри", "тунец", "кревет", "кальмар", "мидии", "морепродукт", "икра"]),
        (Vegetables, ["картоф", "морков", "лук", "чеснок", "помидор", "томат", "огурец", "огурц", "капуст", "свекл", "свёкл", "кабач", "баклажан", "перец", "тыкв", "редис", "редиск", "сельдер", "петрушк", "укроп", "зелен", "шпинат", "салат", "брокколи", "цветная", "стручков", "горош", "кукуруз", "спарж", "авокадо", "гриб", "шампиньон", "вешенк"]),
        (Fruit, ["яблок", "банан", "апельсин", "мандарин", "лимон", "груш", "персик", "абрикос", "слив", "вишн", "черешн", "виноград", "клубник", "малин", "смородин", "черник", "голубик", "арбуз", "дын", "ананас", "киви", "манго", "изюм", "кураг", "чернослив", "фрукт", "ягод"]),
        (Dairy, ["молок", "кефир", "ряженк", "сливк", "сметан", "творог", "сыр", "йогурт", "простокваш", "масло сливочн", "брынз", "моцарел", "пармезан", "фета", "сливочн"]),
        (Grains, ["рис", "греч", "гречк", "пшено", "пшен", "перлов", "булгур", "кускус", "овсян", "геркулес", "макарон", "спагетти", "паст", "вермишел", "лапш", "мука", "крупа", "хлопья", "нут", "чечевиц", "фасол", "горох"]),
        (Bread, ["хлеб", "батон", "булк", "багет", "лаваш", "пита", "тортиль", "выпечк", "круассан", "печенье", "вафл", "сухар"]),
        (Spices, ["соль", "сахар", "перец черн", "перец красн", "паприк", "корица", "куркум", "орегано", "базилик", "тимьян", "розмарин", "лавров", "приправ", "специ", "ванил", "сода", "разрыхлит", "дрожж", "горчиц", "кетчуп", "майонез", "соевый", "уксус", "бульон"]),
        (Grocery, ["масло растительн", "оливков", "подсолнечн", "вода", "сок", "чай", "кофе", "какао", "шоколад", "мед", "мёд", "варень", "джем", "сгущен", "консерв", "томатная паст", "соус", "орех", "миндал", "грецк", "кешью", "фундук", "арахис", "семечк", "кунжут"]),
    ];

    public static string? Classify(string? name)
    {
        if (string.IsNullOrWhiteSpace(name)) return null;
        var normalized = name.Trim().ToLowerInvariant().Replace('ё', 'е');
        foreach (var (category, words) in Rules)
        {
            foreach (var word in words)
            {
                var probe = word.Replace('ё', 'е');
                if (normalized.Contains(probe, StringComparison.Ordinal)) return category;
            }
        }
        return null;
    }

    /// <summary>Canonicalises a free-form unit typed by the user.</summary>
    public static string NormalizeUnit(string? unit)
    {
        if (string.IsNullOrWhiteSpace(unit)) return "шт.";
        var value = unit.Trim().ToLowerInvariant().Replace('.', ' ');
        value = Regex.Replace(value, @"\s+", " ");
        return value switch
        {
            "г" or "гр" or "грамм" or "граммы" or "g" or "gram" => "г",
            "кг" or "килограмм" or "килограммы" or "kg" => "кг",
            "мл" or "миллилитр" or "миллилитры" or "ml" => "мл",
            "л" or "литр" or "литры" or "l" => "л",
            "шт" or "штука" or "штуки" or "штук" or "pcs" => "шт.",
            "уп" or "упаковка" or "упаковки" => "уп.",
            "ст л" or "столовая ложка" or "столовые ложки" => "ст. л.",
            "ч л" or "чайная ложка" or "чайные ложки" => "ч. л.",
            "пучок" or "пучка" => "пучок",
            _ => unit.Trim()
        };
    }
}

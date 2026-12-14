using FamilyRecipes.Api.Data;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Services;

public sealed record EffectiveMenuRule(
    int MealTypeId,
    string Key,
    string Name,
    int SortOrder,
    int PreparationDurationDays,
    int MaxMonthlyOccurrences,
    bool IsActive,
    bool IsHouseholdOverride);

/// <summary>Combines global defaults with the current household's private overrides.</summary>
public sealed class MenuRuleProvider(FamilyRecipesContext db)
{
    public async Task<IReadOnlyDictionary<string, EffectiveMenuRule>> LoadAsync(CancellationToken ct = default)
    {
        var types = await db.MealTypes.AsNoTracking().OrderBy(x => x.SortOrder).ToListAsync(ct);
        var defaults = await db.MenuGenerationRules.AsNoTracking().ToDictionaryAsync(x => x.MealTypeId, ct);
        var overrides = await db.HouseholdMenuGenerationRules.AsNoTracking().ToDictionaryAsync(x => x.MealTypeId, ct);
        var result = new Dictionary<string, EffectiveMenuRule>(StringComparer.OrdinalIgnoreCase);
        foreach (var type in types)
        {
            if (overrides.TryGetValue(type.Id, out var personal))
            {
                result[type.Key] = new(type.Id, type.Key, type.Name, type.SortOrder,
                    personal.PreparationDurationDays, personal.MaxMonthlyOccurrences, personal.IsActive, true);
            }
            else if (defaults.TryGetValue(type.Id, out var standard))
            {
                result[type.Key] = new(type.Id, type.Key, type.Name, type.SortOrder,
                    standard.PreparationDurationDays, standard.MaxMonthlyOccurrences, standard.IsActive, false);
            }
        }
        return result;
    }
}

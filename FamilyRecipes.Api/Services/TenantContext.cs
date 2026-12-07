using System.Security.Claims;

namespace FamilyRecipes.Api.Services;

public sealed class TenantContext(IHttpContextAccessor accessor)
{
    public bool IsRequest => accessor.HttpContext is not null;
    public int? UserId => int.TryParse(accessor.HttpContext?.User.FindFirstValue("sub"), out var id) ? id : null;
    public int? HouseholdId => int.TryParse(accessor.HttpContext?.User.FindFirstValue("household_id"), out var id) ? id : null;
    public bool IsAuthenticated => accessor.HttpContext?.User.Identity?.IsAuthenticated == true;
}

using FamilyRecipes.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Services;

/// <summary>Rejects tenant API calls when the signed household claim is absent or membership has ended.</summary>
public sealed class RequireActiveHouseholdFilter(FamilyRecipesContext db, TenantContext tenant) : IAsyncActionFilter
{
    public async Task OnActionExecutionAsync(ActionExecutingContext context, ActionExecutionDelegate next)
    {
        if (!tenant.IsAuthenticated || tenant.UserId is not int userId || tenant.HouseholdId is not int householdId || householdId <= 0)
        {
            context.Result = new ForbidResult();
            return;
        }

        var isMember = await db.HouseholdMemberships.AsNoTracking()
            .AnyAsync(x => x.UserId == userId && x.HouseholdId == householdId, context.HttpContext.RequestAborted);
        if (!isMember)
        {
            context.Result = new ForbidResult();
            return;
        }

        await next();
    }
}

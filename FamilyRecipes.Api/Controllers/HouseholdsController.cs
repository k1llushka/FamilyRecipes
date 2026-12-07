using System.Security.Cryptography;
using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

[ApiController, Authorize, Route("api/households")]
public sealed class HouseholdsController(FamilyRecipesContext db) : ControllerBase
{
    private int UserId => int.Parse(User.FindFirst("sub")!.Value);

    [HttpGet]
    public async Task<IActionResult> List(CancellationToken ct) => Ok(await db.HouseholdMemberships.AsNoTracking().Where(x => x.UserId == UserId).Include(x => x.Household).Select(x => new { id = x.HouseholdId, name = x.Household!.Name, role = x.Role }).ToListAsync(ct));

    [HttpGet("{id:int}/members")]
    public async Task<IActionResult> Members(int id, CancellationToken ct)
    {
        if (!await IsMember(id, ct)) return Forbid();
        return Ok(await db.HouseholdMemberships.AsNoTracking().Where(x => x.HouseholdId == id).Include(x => x.User).Select(x => new { userId = x.UserId, email = x.User!.Email, displayName = x.User.DisplayName, role = x.Role, joinedAt = x.JoinedAt }).ToListAsync(ct));
    }

    [HttpPost]
    public async Task<IActionResult> Create(HouseholdInput input, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(input.Name)) return BadRequest(new { error = "Укажите название домохозяйства." });
        var h = new Household { Name = input.Name.Trim(), OwnerUserId = UserId };
        db.Households.Add(h); db.HouseholdMemberships.Add(new HouseholdMembership { Household = h, UserId = UserId, Role = "Owner" });
        await db.SaveChangesAsync(ct); return Ok(new { id = h.Id, name = h.Name, role = "Owner" });
    }

    [HttpPost("{id:int}/invites")]
    public async Task<IActionResult> Invite(int id, InviteInput input, CancellationToken ct)
    {
        var membership = await db.HouseholdMemberships.FirstOrDefaultAsync(x => x.HouseholdId == id && x.UserId == UserId, ct);
        if (membership is null || membership.Role is not ("Owner" or "Admin")) return Forbid();
        var raw = Convert.ToBase64String(RandomNumberGenerator.GetBytes(32));
        var invite = new HouseholdInvite { HouseholdId = id, Email = AuthService.NormalizeEmail(input.Email), TokenHash = AuthService.HashToken(raw), CreatedByUserId = UserId, ExpiresAt = DateTime.UtcNow.AddDays(7) };
        db.HouseholdInvites.Add(invite); await db.SaveChangesAsync(ct); return Ok(new { inviteToken = raw, expiresAt = invite.ExpiresAt });
    }

    [HttpPost("invites/accept")]
    public async Task<IActionResult> Accept(RefreshInput input, CancellationToken ct)
    {
        var invite = await db.HouseholdInvites.FirstOrDefaultAsync(x => x.TokenHash == AuthService.HashToken(input.RefreshToken) && x.Status == "Pending" && x.ExpiresAt > DateTime.UtcNow, ct);
        if (invite is null) return NotFound(new { error = "Приглашение недействительно или истекло." });
        var invitedUser = await db.Users.AsNoTracking().Where(x => x.Id == UserId && x.IsActive).Select(x => x.Email).FirstOrDefaultAsync(ct);
        if (invitedUser is null || !string.Equals(AuthService.NormalizeEmail(invitedUser), invite.Email, StringComparison.Ordinal)) return Forbid();
        if (await db.HouseholdMemberships.AnyAsync(x => x.HouseholdId == invite.HouseholdId && x.UserId == UserId, ct)) return Conflict(new { error = "Пользователь уже состоит в домохозяйстве." });
        db.HouseholdMemberships.Add(new HouseholdMembership { HouseholdId = invite.HouseholdId, UserId = UserId, Role = "Member" }); invite.Status = "Accepted"; await db.SaveChangesAsync(ct); return Ok(new { householdId = invite.HouseholdId });
    }

    [HttpPost("{id:int}/leave")]
    public async Task<IActionResult> Leave(int id, CancellationToken ct)
    {
        var membership = await db.HouseholdMemberships.FirstOrDefaultAsync(x => x.HouseholdId == id && x.UserId == UserId, ct);
        if (membership is null) return NotFound(); if (membership.Role == "Owner") return BadRequest(new { error = "Владелец не может покинуть домохозяйство." });
        db.HouseholdMemberships.Remove(membership); await db.SaveChangesAsync(ct); return NoContent();
    }

    private Task<bool> IsMember(int id, CancellationToken ct) => db.HouseholdMemberships.AnyAsync(x => x.HouseholdId == id && x.UserId == UserId, ct);
}

using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

public sealed record RegisterInput(string Email,string Password,string DisplayName,string HouseholdName);
public sealed record LoginInput(string Email,string Password);
public sealed record RefreshInput(string RefreshToken,int? HouseholdId=null);
public sealed record HouseholdInput(string Name);
public sealed record InviteInput(string Email);

public sealed record UpdateProfileInput(string DisplayName);

[ApiController,Route("api/auth")]
public sealed class AuthController(FamilyRecipesContext db,AuthService auth):ControllerBase
{
    [AllowAnonymous,HttpPost("register")]
    public async Task<IActionResult> Register(RegisterInput input,CancellationToken ct){if(string.IsNullOrWhiteSpace(input.Email)||input.Email.Length>160||string.IsNullOrWhiteSpace(input.Password)||input.Password.Length<8||string.IsNullOrWhiteSpace(input.DisplayName)||string.IsNullOrWhiteSpace(input.HouseholdName))return BadRequest(new{error="Укажите email, пароль не короче 8 символов, имя и название домохозяйства."});var email=AuthService.NormalizeEmail(input.Email);if(await db.Users.AnyAsync(x=>x.Email==email,ct))return Conflict(new{error="Пользователь с таким email уже зарегистрирован."});var user=new AppUser{Email=email,DisplayName=input.DisplayName.Trim(),PasswordHash=AuthService.HashPassword(input.Password)};var household=new Household{Name=input.HouseholdName.Trim(),Owner=user};user.Memberships.Add(new HouseholdMembership{Household=household,Role="Owner"});db.Users.Add(user);await db.SaveChangesAsync(ct);return Ok(await Tokens(user, user.Memberships[0],ct));}
    [AllowAnonymous,HttpPost("login")]
    public async Task<IActionResult> Login(LoginInput input,CancellationToken ct){var user=await db.Users.Include(x=>x.Memberships).FirstOrDefaultAsync(x=>x.Email==AuthService.NormalizeEmail(input.Email)&&x.IsActive,ct);if(user is null||!AuthService.VerifyPassword(input.Password,user.PasswordHash))return Unauthorized(new{error="Неверный email или пароль."});var membership=user.Memberships.OrderBy(x=>x.JoinedAt).FirstOrDefault();return membership is null?Unauthorized(new{error="У пользователя нет активного домохозяйства."}):Ok(await Tokens(user,membership,ct));}
    [AllowAnonymous,HttpPost("refresh")]
    public async Task<IActionResult> Refresh(RefreshInput input,CancellationToken ct){var result=await auth.ConsumeRefreshAsync(input.RefreshToken,input.HouseholdId,ct);if(result is null)return Unauthorized(new{error="Сессия истекла или домохозяйство недоступно. Войдите снова."});var (user,membership)=result.Value;return Ok(await Tokens(user,membership,ct));}
    [Authorize,HttpPost("logout")]
    public async Task<IActionResult> Logout(RefreshInput input,CancellationToken ct){var row=await db.RefreshSessions.FirstOrDefaultAsync(x=>x.TokenHash==AuthService.HashToken(input.RefreshToken)&&x.RevokedAt==null,ct);if(row is not null){row.RevokedAt=DateTime.UtcNow;await db.SaveChangesAsync(ct);}return NoContent();}
    [Authorize,HttpGet("me")]
    public async Task<IActionResult> Me(CancellationToken ct){var id=int.Parse(User.FindFirst("sub")!.Value);var user=await db.Users.AsNoTracking().Include(x=>x.Memberships).ThenInclude(x=>x.Household).FirstAsync(x=>x.Id==id,ct);return Ok(new{id=user.Id,email=user.Email,displayName=user.DisplayName,households=user.Memberships.Select(x=>new{id=x.HouseholdId,name=x.Household!.Name,role=x.Role})});}
    [Authorize,HttpPut("me")]
    public async Task<IActionResult> UpdateMe(UpdateProfileInput input,CancellationToken ct){if(string.IsNullOrWhiteSpace(input.DisplayName)||input.DisplayName.Length>120)return BadRequest(new{error="Имя должно быть от 1 до 120 символов."});var id=int.Parse(User.FindFirst("sub")!.Value);var user=await db.Users.FirstAsync(x=>x.Id==id,ct);user.DisplayName=input.DisplayName.Trim();await db.SaveChangesAsync(ct);return NoContent();}
    private async Task<object> Tokens(AppUser user,HouseholdMembership membership,CancellationToken ct){var refresh=await auth.IssueRefreshAsync(user,ct);return new{accessToken=auth.IssueAccessToken(user,membership.HouseholdId,membership.Role),refreshToken=refresh.Token,expiresAt=DateTime.UtcNow.AddMinutes(20),householdId=membership.HouseholdId,role=membership.Role};}
}

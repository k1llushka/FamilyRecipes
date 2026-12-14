using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

namespace FamilyRecipes.Api.Services;

public sealed class AuthService(FamilyRecipesContext db,IConfiguration configuration)
{
    private string Secret=>configuration["Auth:SigningKey"]??"development-only-change-this-signing-key-32-chars";
    public static string NormalizeEmail(string email)=>email.Trim().ToLowerInvariant();
    public static string HashPassword(string password){var salt=RandomNumberGenerator.GetBytes(16);var hash=Rfc2898DeriveBytes.Pbkdf2(password,salt,120_000,HashAlgorithmName.SHA256,32);return $"v1:{Convert.ToBase64String(salt)}:{Convert.ToBase64String(hash)}";}
    public static bool VerifyPassword(string password,string encoded){var p=encoded.Split(':');if(p.Length!=3)return false;var salt=Convert.FromBase64String(p[1]);var expected=Convert.FromBase64String(p[2]);var actual=Rfc2898DeriveBytes.Pbkdf2(password,salt,120_000,HashAlgorithmName.SHA256,expected.Length);return CryptographicOperations.FixedTimeEquals(actual,expected);}
    public string IssueAccessToken(AppUser user,int householdId,string role){var key=new SymmetricSecurityKey(Encoding.UTF8.GetBytes(Secret));var creds=new SigningCredentials(key,SecurityAlgorithms.HmacSha256);var claims=new[]{new Claim(JwtRegisteredClaimNames.Sub,user.Id.ToString()),new Claim(ClaimTypes.Name,user.DisplayName),new Claim(ClaimTypes.Email,user.Email),new Claim("household_id",householdId.ToString()),new Claim(ClaimTypes.Role,role)};return new JwtSecurityTokenHandler().WriteToken(new JwtSecurityToken(claims:claims,expires:DateTime.UtcNow.AddMinutes(20),signingCredentials:creds));}
    public async Task<(string Token,DateTime ExpiresAt)> IssueRefreshAsync(AppUser user,CancellationToken ct){var raw=Convert.ToBase64String(RandomNumberGenerator.GetBytes(48));db.RefreshSessions.Add(new RefreshSession{UserId=user.Id,TokenHash=HashToken(raw),ExpiresAt=DateTime.UtcNow.AddDays(30)});await db.SaveChangesAsync(ct);return(raw,DateTime.UtcNow.AddDays(30));}
    public static string HashToken(string token)=>Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));
    public async Task<(AppUser User,HouseholdMembership Membership)?> ConsumeRefreshAsync(string token,int? requestedHouseholdId,CancellationToken ct)
    {
        var now=DateTime.UtcNow;
        var row=await db.RefreshSessions.Include(x=>x.User).ThenInclude(x=>x!.Memberships)
            .FirstOrDefaultAsync(x=>x.TokenHash==HashToken(token)&&x.RevokedAt==null&&x.ExpiresAt>now,ct);
        if(row?.User is null||!row.User.IsActive)return null;
        var membership=requestedHouseholdId.HasValue
            ? row.User.Memberships.FirstOrDefault(x=>x.HouseholdId==requestedHouseholdId.Value)
            : row.User.Memberships.OrderBy(x=>x.JoinedAt).FirstOrDefault();
        if(membership is null)return null;
        var consumed=await db.RefreshSessions.Where(x=>x.Id==row.Id&&x.RevokedAt==null&&x.ExpiresAt>now)
            .ExecuteUpdateAsync(setters=>setters.SetProperty(x=>x.RevokedAt,now),ct);
        return consumed==1?(row.User,membership):null;
    }
}

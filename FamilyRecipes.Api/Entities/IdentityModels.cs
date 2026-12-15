using System.ComponentModel.DataAnnotations;

namespace FamilyRecipes.Api.Entities;

public sealed class AppUser
{
    public int Id { get; set; }
    [Required,MaxLength(160)] public string Email { get; set; }="";
    [Required,MaxLength(160)] public string PasswordHash { get; set; }="";
    [Required,MaxLength(120)] public string DisplayName { get; set; }="";
    public DateTime CreatedAt { get; set; }=DateTime.UtcNow;
    public bool IsActive { get; set; }=true;
    public List<HouseholdMembership> Memberships { get; set; }=[];
}

public sealed class Household
{
    public int Id { get; set; }
    [Required,MaxLength(160)] public string Name { get; set; }="";
    public int OwnerUserId { get; set; }
    public AppUser? Owner { get; set; }
    public DateTime CreatedAt { get; set; }=DateTime.UtcNow;
    public List<HouseholdMembership> Members { get; set; }=[];
}

public sealed class HouseholdMembership
{
    public int HouseholdId { get; set; }
    public Household? Household { get; set; }
    public int UserId { get; set; }
    public AppUser? User { get; set; }
    [Required,MaxLength(20)] public string Role { get; set; }="Member";
    public DateTime JoinedAt { get; set; }=DateTime.UtcNow;
}

public sealed class RefreshSession
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public AppUser? User { get; set; }
    [Required,MaxLength(128)] public string TokenHash { get; set; }="";
    public DateTime ExpiresAt { get; set; }
    public DateTime CreatedAt { get; set; }=DateTime.UtcNow;
    public DateTime? RevokedAt { get; set; }
}

public sealed class HouseholdInvite
{
    public int Id { get; set; }
    public int HouseholdId { get; set; }
    public Household? Household { get; set; }
    [Required,MaxLength(160)] public string Email { get; set; }="";
    [Required,MaxLength(128)] public string TokenHash { get; set; }="";
    [Required,MaxLength(20)] public string Status { get; set; }="Pending";
    public DateTime ExpiresAt { get; set; }
    public int CreatedByUserId { get; set; }
    public DateTime CreatedAt { get; set; }=DateTime.UtcNow;
}

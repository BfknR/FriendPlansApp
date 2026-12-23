using System.Security.Claims;
using Microsoft.IdentityModel.JsonWebTokens;

namespace Api;

public static class ClaimsPrincipalExtensions
{
    public static int GetUserId(this ClaimsPrincipal user)
    {
        string sub = user.FindFirstValue(JwtRegisteredClaimNames.Sub)
            ?? throw new InvalidOperationException("Token has no sub claim.");
        return int.Parse(sub);
    }
}
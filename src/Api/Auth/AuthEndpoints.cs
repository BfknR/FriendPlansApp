using Infrastructure;
using Microsoft.EntityFrameworkCore;
using Google.Apis.Auth;

namespace Api;

public static class AuthEndpoints
{
    public static void MapAuthEndpoints(this IEndpointRouteBuilder app, string googleClientId)
    {
        app.MapPost("/auth/google", async (TokenService tokenService, GoogleLoginRequest request, FriendPlansDbContext db) =>
        {
            GoogleJsonWebSignature.Payload payload;

            try
            {
                payload = await GoogleJsonWebSignature.ValidateAsync(request.IdToken,
                    new GoogleJsonWebSignature.ValidationSettings { Audience = [googleClientId] });
            }
            catch (InvalidJwtException)
            {
                return Results.Unauthorized();
            }

            User? user = await db.Users.FirstOrDefaultAsync(u => u.GoogleSub == payload.Subject);

            if (user is null)
            {
                user = new User(
                    Id: 0,
                    Name: payload.Name ?? payload.Email,
                    GoogleSub: payload.Subject
                );
                db.Users.Add(user);
                await db.SaveChangesAsync();
            }

            return Results.Ok(new { token = tokenService.CreateToken(user.Id) });
        }).AllowAnonymous();
    }
}
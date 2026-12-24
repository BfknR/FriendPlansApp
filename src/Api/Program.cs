using Infrastructure;
using Api;
using Domain;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.IdentityModel.JsonWebTokens;
using Google.Apis.Auth;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddDbContext<FriendPlansDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("FriendPlans")).UseSnakeCaseNamingConvention());

string issuer = builder.Configuration["Jwt:Issuer"]
    ?? throw new InvalidOperationException("Jwt:Issuer is missing.");
string audience = builder.Configuration["Jwt:Audience"]
    ?? throw new InvalidOperationException("Jwt:Audience is missing.");
string key = builder.Configuration["Jwt:Key"]
    ?? throw new InvalidOperationException("Jwt:Key is missing. Set it with dotnet user-secrets.");

SymmetricSecurityKey signingKey = new(Convert.FromBase64String(key));

string googleClientId = builder.Configuration["Google:ClientId"]
    ?? throw new InvalidOperationException("Google:ClientId is missing.");

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidIssuer = issuer,
            ValidAudience = audience,
            IssuerSigningKey = signingKey
        };
        options.MapInboundClaims = false;
    });

builder.Services.AddAuthorizationBuilder()
    .SetFallbackPolicy(new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build());

builder.Services.AddSingleton(new TokenService(issuer, audience, signingKey));

var app = builder.Build();

app.UseAuthentication();
app.UseAuthorization();

if (app.Environment.IsDevelopment())
{
    app.MapPost("/dev/token/{userId}", (TokenService tokenService, int userId) =>
    {
        return Results.Ok(new { token = tokenService.CreateToken(userId) });
    }).AllowAnonymous();
}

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

app.MapMeEndpoints();
app.MapGroupEndpoints();

app.Run();

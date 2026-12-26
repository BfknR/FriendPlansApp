using Infrastructure;
using Api;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;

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
        // By default ASP.NET renames some claims to long names,
        // this line turns that off so we can get UserId from the sub.
        options.MapInboundClaims = false;
    });

// Every endpoint requires authentication
// except stated otherwise with .AllowAnonymous().
builder.Services.AddAuthorizationBuilder()
    .SetFallbackPolicy(new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build());

builder.Services.AddSingleton(new TokenService(issuer, audience, signingKey));

builder.Services.AddCors(options =>
    options.AddDefaultPolicy(policy => policy
    .WithOrigins("http://localhost:8080")
    .AllowAnyHeader()
    .AllowAnyMethod())
);

var app = builder.Build();

app.UseCors();
app.UseAuthentication();
app.UseAuthorization();

if (app.Environment.IsDevelopment())
    app.MapDevEndpoints();

app.MapAuthEndpoints(googleClientId);
app.MapMeEndpoints();
app.MapGroupEndpoints();
app.MapInviteEndpoints();

app.Run();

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

var app = builder.Build();

string CreateToken(int userId)
{
    var descriptor = new SecurityTokenDescriptor
    {
        Subject = new ClaimsIdentity([new Claim(JwtRegisteredClaimNames.Sub, userId.ToString())]),
        Issuer = issuer,
        Audience = audience,
        Expires = DateTime.UtcNow.AddHours(1),
        SigningCredentials = new SigningCredentials(signingKey, SecurityAlgorithms.HmacSha256)
    };
    return new JsonWebTokenHandler().CreateToken(descriptor);
}

app.UseAuthentication();
app.UseAuthorization();

if (app.Environment.IsDevelopment())
{
    app.MapPost("/dev/token/{userId}", (int userId) =>
    {
        return Results.Ok(new { token = CreateToken(userId) });
    }).AllowAnonymous();

}

app.MapPost("/auth/google", async (GoogleLoginRequest request, FriendPlansDbContext db) =>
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

    return Results.Ok(new { token = CreateToken(user.Id) });
}).AllowAnonymous();

app.MapGet("/me/schedule", async (FriendPlansDbContext db, ClaimsPrincipal user) =>
{
    int currentUserId = user.GetUserId();

    WeeklyScheduleRow? schedule = await db.WeeklySchedules
        .FirstOrDefaultAsync(s => s.UserId == currentUserId);

    return Results.Ok(schedule ?? WeeklyScheduleRow.Empty(currentUserId));
});

app.MapPut("/me/schedule", async (FriendPlansDbContext db, ClaimsPrincipal user, SaveScheduleRequest request) =>
{
    int currentUserId = user.GetUserId();

    if (!request.IsValid())
        return Results.BadRequest("The schedule is not valid.");

    WeeklyScheduleRow updatedSchedule = request.ToSchedule(currentUserId);

    if (!await db.WeeklySchedules.AnyAsync(s => s.UserId == currentUserId))
        db.WeeklySchedules.Add(updatedSchedule);
    else
        db.WeeklySchedules.Update(updatedSchedule);

    await db.SaveChangesAsync();

    return Results.Ok(updatedSchedule);
});

app.MapPut("/me/exceptions/{date}", async (DateOnly date, FriendPlansDbContext db, ClaimsPrincipal user, SaveExceptionRequest request) =>
{
    int currentUserId = user.GetUserId();
    if (!request.IsValid())
        return Results.BadRequest("The mask is not valid.");

    ScheduleExceptionRow updatedException = new(currentUserId, date, request.Mask);

    if (!await db.ScheduleExceptions.AnyAsync(s => s.UserId == currentUserId && s.Date == date))
        db.ScheduleExceptions.Add(updatedException);
    else
        db.ScheduleExceptions.Update(updatedException);

    await db.SaveChangesAsync();

    return Results.Ok(updatedException);
});

app.MapDelete("/me/exceptions/{date}", async (DateOnly date, FriendPlansDbContext db, ClaimsPrincipal user) =>
{
    int currentUserId = user.GetUserId();

    ScheduleExceptionRow? scheduleException = await db.ScheduleExceptions.FirstOrDefaultAsync(s => s.UserId == currentUserId && s.Date == date);

    if (scheduleException != null)
    {
        db.ScheduleExceptions.Remove(scheduleException);
        await db.SaveChangesAsync();
    }

    return Results.NoContent();
});

app.MapGet("/me/exceptions", async (FriendPlansDbContext db, ClaimsPrincipal user) =>
{
    int currentUserId = user.GetUserId();

    return Results.Ok(
        await db.ScheduleExceptions
            .Where(e => e.UserId == currentUserId && e.Date >= DateOnly.FromDateTime(DateTime.Today))
            .OrderBy(e => e.Date)
            .ToListAsync());
});

app.MapPost("/groups", async (FriendPlansDbContext db, ClaimsPrincipal user, CreateGroupRequest request) =>
{
    int currentUserId = user.GetUserId();

    await using var transaction = await db.Database.BeginTransactionAsync();

    Group group = new(Id: 0, Name: request.Name);
    db.Groups.Add(group);
    await db.SaveChangesAsync();

    Membership membership = new(GroupId: group.Id, UserId: currentUserId);
    db.Memberships.Add(membership);
    await db.SaveChangesAsync();

    await transaction.CommitAsync();

    return Results.Created($"/groups/{group.Id}", group);
});

app.MapGet("/groups", async (FriendPlansDbContext db, ClaimsPrincipal user) =>
{
    int currentUserId = user.GetUserId();

    List<Group> groups = await db.Groups.Where(g => db.Memberships
        .Any(m => m.GroupId == g.Id && m.UserId == currentUserId))
        .OrderBy(g => g.Name)
        .ToListAsync();

    return Results.Ok(groups);
});

app.MapGet("/groups/{id}", async (FriendPlansDbContext db, ClaimsPrincipal user, int id) =>
{
    int currentUserId = user.GetUserId();

    if (!await db.Memberships.AnyAsync(m => m.GroupId == id && m.UserId == currentUserId))
        return Results.NotFound("There's no group you belong to.");

    Group? group = await db.Groups.FirstOrDefaultAsync(g => g.Id == id);

    if (group is null)
        return Results.NotFound("Group couldn't be found.");

    List<User> members = await db.Users.Where(u => db.Memberships.Any(m => m.GroupId == group.Id && m.UserId == u.Id)).ToListAsync();

    GroupDetailsResponse groupDetails = new(group.Id, group.Name, members);

    return Results.Ok(groupDetails);
});

app.MapPost("/groups/{groupId}/members", async (FriendPlansDbContext db, ClaimsPrincipal user, int groupId, AddMemberRequest request) =>
{
    int currentUserId = user.GetUserId();

    if (!await db.Memberships.AnyAsync(m => m.UserId == currentUserId && m.GroupId == groupId))
        return Results.NotFound("You are not on the group.");

    if (!await db.Users.AnyAsync(u => u.Id == request.UserId))
        return Results.NotFound("User doesn't exist.");

    if (await db.Memberships.AnyAsync(m => m.UserId == request.UserId && m.GroupId == groupId))
        return Results.Conflict($"User {request.UserId} is already on group {groupId}.");

    Membership membership = new(groupId, request.UserId);
    db.Memberships.Add(membership);
    await db.SaveChangesAsync();

    return Results.Created($"/groups/{groupId}/members/{request.UserId}", membership);
});

app.MapGet("/groups/{groupId}/availability", async (FriendPlansDbContext db, ClaimsPrincipal user, int groupId, DateOnly weekStart, int minFree) =>
{
    int currentUserId = user.GetUserId();

    if (!await db.Memberships.AnyAsync(m => m.UserId == currentUserId && m.GroupId == groupId))
        return Results.NotFound("Group not found.");

    if (minFree < 1)
        return Results.BadRequest("Parameter minFree can't be lower than 1.");

    List<int> memberIds = await db.Memberships.Where(m => m.GroupId == groupId).Select(m => m.UserId).ToListAsync();

    List<WeeklyScheduleRow> weeklySchedules = await db.WeeklySchedules.Where(s => memberIds.Contains(s.UserId)).ToListAsync();

    List<ScheduleExceptionRow> exceptionRows = await db.ScheduleExceptions
        .Where(e => memberIds
        .Contains(e.UserId) && e.Date >= weekStart && e.Date < weekStart.AddDays(7))
        .ToListAsync();

    List<WeeklySchedule> membersSchedules = [];

    foreach (int id in memberIds)
    {
        WeeklyScheduleRow scheduleRow = weeklySchedules.FirstOrDefault(s => s.UserId == id) ?? WeeklyScheduleRow.Empty(id);
        membersSchedules.Add(scheduleRow.ToDomain([.. exceptionRows.Where(e => e.UserId == id)]));
    }
    return Results.Ok(
        AvailabilityCalculator.FindBestWindows(
            schedules: membersSchedules,
            weekStart: weekStart,
            minFree: minFree
        ));
});

app.Run();

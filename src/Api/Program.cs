using Infrastructure;
using Microsoft.EntityFrameworkCore;
using Api;

const int currentUserId = 1;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddDbContext<FriendPlansDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("FriendPlans")).UseSnakeCaseNamingConvention());

var app = builder.Build();

app.MapGet("/me/schedule", async (FriendPlansDbContext db) =>
{
    WeeklyScheduleRow? schedule = await db.WeeklySchedules
        .FirstOrDefaultAsync(s => s.UserId == currentUserId);

    return Results.Ok(schedule ?? WeeklyScheduleRow.Empty(currentUserId));
});

app.MapPut("/me/schedule", async (FriendPlansDbContext db, SaveScheduleRequest request) =>
{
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

app.Run();

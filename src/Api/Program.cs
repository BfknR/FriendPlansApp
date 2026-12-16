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

app.MapPut("/me/exceptions/{date}", async (DateOnly date, FriendPlansDbContext db, SaveExceptionRequest request) =>
{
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

app.MapDelete("/me/exceptions/{date}", async (DateOnly date, FriendPlansDbContext db) =>
{
    ScheduleExceptionRow? scheduleException = await db.ScheduleExceptions.FirstOrDefaultAsync(s => s.UserId == currentUserId && s.Date == date);

    if (scheduleException != null)
    {
        db.ScheduleExceptions.Remove(scheduleException);
        await db.SaveChangesAsync();
    }

    return Results.NoContent();
});

app.MapGet("/me/exceptions", async (FriendPlansDbContext db) =>
{
    return Results.Ok(
        await db.ScheduleExceptions
            .Where(e => e.UserId == currentUserId && e.Date >= DateOnly.FromDateTime(DateTime.Today))
            .OrderBy(e => e.Date)
            .ToListAsync());
});

app.MapPost("/groups", async (FriendPlansDbContext db, CreateGroupRequest request) =>
{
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

app.MapGet("/groups", async (FriendPlansDbContext db) =>
{
    List<Group> groups = await db.Groups.Where(g => db.Memberships
        .Any(m => m.GroupId == g.Id && m.UserId == currentUserId))
        .OrderBy(g => g.Name)
        .ToListAsync();

    return Results.Ok(groups);
});

app.Run();

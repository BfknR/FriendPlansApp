using System.Security.Claims;
using Infrastructure;
using Microsoft.EntityFrameworkCore;

namespace Api;

public static class MeEndpoints
{
    public static void MapMeEndpoints(this IEndpointRouteBuilder app)
    {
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
    }
}
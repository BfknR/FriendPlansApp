using Infrastructure;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using Domain;

namespace Api;

public static class GroupEndpoints
{
    public static void MapGroupEndpoints(this IEndpointRouteBuilder app)
    {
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

            List<GroupUserResponse> members = await db.Users
                .Where(u => db.Memberships
                    .Any(m => m.GroupId == group.Id && m.UserId == u.Id))
                .OrderBy(u => u.Name)
                .Select(u => new GroupUserResponse(u.Id, u.Name))
                .ToListAsync();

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
    }
}
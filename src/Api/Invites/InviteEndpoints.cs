using System.Security.Claims;
using System.Security.Cryptography;
using Infrastructure;
using Microsoft.EntityFrameworkCore;

namespace Api;

public static class InviteEndpoints
{
    public static void MapInviteEndpoints(this IEndpointRouteBuilder app)
    {
        app.MapPost("/groups/{groupId}/invites", async (FriendPlansDbContext db, ClaimsPrincipal user, int groupId) =>
        {
            int currentUserId = user.GetUserId();

            if (!await db.Memberships.AnyAsync(m => m.UserId == currentUserId && m.GroupId == groupId))
                return Results.NotFound($"You are not on a group with Id {groupId}.");

            string token = RandomNumberGenerator.GetHexString(32);

            Invite invite = new(
                GroupId: groupId,
                Token: token,
                ExpiresAt: DateTime.UtcNow.AddDays(7)
            );

            db.Invites.Add(invite);
            await db.SaveChangesAsync();

            return Results.Created($"/groups/{groupId}/invites/{invite.Token}",
                new InviteResponse(invite.Token, invite.ExpiresAt));
        });

        app.MapPost("/invites/{token}/accept", async (FriendPlansDbContext db, ClaimsPrincipal user, string token) =>
        {
            Invite? invite = await db.Invites.FirstOrDefaultAsync(i => i.Token == token);
            if (invite == null || invite.ExpiresAt < DateTime.UtcNow)
                return Results.NotFound("Invitation not found.");

            int currentUserId = user.GetUserId();

            if (!await db.Memberships.AnyAsync(m => m.GroupId == invite.GroupId && m.UserId == currentUserId))
            {
                db.Memberships.Add(new Membership(invite.GroupId, currentUserId));
                await db.SaveChangesAsync();
            }

            return Results.Ok(new { groupId = invite.GroupId });
        });
    }
}
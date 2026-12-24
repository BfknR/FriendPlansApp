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

            Invite invite = new Invite(
                GroupId: groupId,
                Token: token,
                ExpiresAt: DateTime.UtcNow.AddDays(7)
            );

            db.Invites.Add(invite);
            await db.SaveChangesAsync();

            return Results.Created($"/groups/{groupId}/Invites/{invite.Token}", invite);
        });
    }
}
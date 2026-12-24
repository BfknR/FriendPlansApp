namespace Infrastructure;

public record Invite(int GroupId, string Token, DateTime ExpiresAt);
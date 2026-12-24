namespace Api;

public static class DevEndpoints
{
    public static void MapDevEndpoints(this IEndpointRouteBuilder app)
    {
        app.MapPost("/dev/token/{userId}", (TokenService tokenService, int userId) =>
        {
            return Results.Ok(new { token = tokenService.CreateToken(userId) });
        }).AllowAnonymous();
    }
}
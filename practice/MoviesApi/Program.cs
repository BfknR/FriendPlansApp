using Microsoft.EntityFrameworkCore;

WebApplicationBuilder builder = WebApplication.CreateBuilder(args);
builder.Services.AddDbContext<MoviesDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("Movies")).UseSnakeCaseNamingConvention());
WebApplication app = builder.Build();

app.MapGet("/", () => "Hello World!");
app.MapGet("/me", () => "Adrián Jaime Pastor");

app.MapGet("/movies", async (MoviesDbContext db) => await db.Movies.ToListAsync());
app.MapGet("/movies/{id}", async (MoviesDbContext db, int id) =>
{
    return await db.Movies.FirstOrDefaultAsync(m => m.Id == id) is Movie movie
        ? Results.Ok(movie)
        : Results.NotFound();
});

app.MapPost("/movies", async (MoviesDbContext db, CreateMovieRequest request) =>
{
    Movie movie = new(Id: 0, request.Title, request.Year, request.Director, request.LengthMinutes);
    db.Movies.Add(movie);
    await db.SaveChangesAsync();
    return Results.Created($"/movies/{movie.Id}", movie);
});

app.MapDelete("/movies/{id}", async (MoviesDbContext db, int id) =>
{
    Movie? movie = await db.Movies.FirstOrDefaultAsync(m => m.Id == id);

    if (movie == null)
    {
        return Results.NotFound();
    }

    db.Movies.Remove(movie);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

app.MapPut("/movies/{id}", async (MoviesDbContext db, int id, CreateMovieRequest request) =>
{
    if (!await db.Movies.AnyAsync(m => m.Id == id))
    {
        return Results.NotFound();
    }

    Movie updatedMovie = new(id, request.Title, request.Year, request.Director, request.LengthMinutes);
    db.Movies.Update(updatedMovie);
    await db.SaveChangesAsync();

    return Results.Ok(updatedMovie);
});

app.Run();

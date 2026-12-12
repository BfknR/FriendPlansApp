WebApplicationBuilder builder = WebApplication.CreateBuilder(args);
WebApplication app = builder.Build();

app.MapGet("/", () => "Hello World!");
app.MapGet("/me", () => "Adrián Jaime Pastor");

List<Movie> movies = new List<Movie>
{
    new Movie(1, "The Matrix", 1999),
    new Movie(2, "Inception", 2010),
    new Movie(3, "Interstellar", 2014)
};
int nextId = 4;

app.MapGet("/movies", () => movies);
app.MapGet("/movies/{id}", (int id) =>
    {
        return movies.FirstOrDefault(m => m.Id == id) is Movie movie ? Results.Ok(movie) : Results.NotFound();
    }
);

app.MapPost("/movies", (CreateMovieRequest request) =>
{
    Movie movie = new(nextId++, request.Title, request.Year);
    movies.Add(movie);
    return Results.Created($"/movies/{movie.Id}", movie);
});

app.MapDelete("/movies/{id}", (int id) =>
{
    Movie? movie = movies.FirstOrDefault(m => m.Id == id);
    if (movie == null)
    {
        return Results.NotFound();
    }

    movies.Remove(movie);
    return Results.NoContent();
});

app.MapPut("/movies/{id}", (int id, CreateMovieRequest request) =>
{
    int index = movies.FindIndex(m => m.Id == id);
    if (index == -1)
    {
        return Results.NotFound();
    }

    Movie updatedMovie = new(id, request.Title, request.Year);
    movies[index] = updatedMovie;

    return Results.Ok(updatedMovie);
});

app.Run();

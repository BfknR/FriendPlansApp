using Infrastructure;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddDbContext<FriendPlansDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("FriendPlans")).UseSnakeCaseNamingConvention());

var app = builder.Build();

app.MapGet("/", () => "Hello World!");

app.Run();

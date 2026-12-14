# Friend Plans App

Find out when your friends are actually free. Everyone sets their weekly schedule once, joins their friend groups, and the app shows the times when the whole group, or most of it, can meet. The plan itself still gets confirmed in WhatsApp.

> **Status: early development.** The availability algorithm works and is tested. There is no API, database or client app yet.

I'm a Unity/C# developer moving into backend engineering, and this is the project I'm learning with.

## How it works

1. Each friend has a **weekly schedule**: the hours they are usually free on each day of the week.
2. **Exceptions** replace the usual hours on specific dates, such as a holiday or a busy Friday.
3. For a given week, the app counts how many friends are free at each hour and joins consecutive hours into **time windows**.
4. Windows are ranked by number of people first, then by length.

```csharp
WeeklySchedule ana = new(Days: new()
{
    [DayOfWeek.Friday] = DayAvailability.FromHours(19, 23),
    [DayOfWeek.Saturday] = DayAvailability.FromHours(10, 14),
});
WeeklySchedule leo = new(Days: new()
{
    [DayOfWeek.Friday] = DayAvailability.FromHours(20, 22),
    [DayOfWeek.Saturday] = DayAvailability.FromHours(10, 14),
});

List<TimeWindow> best = AvailabilityCalculator.FindBestWindows(
    [ana, leo],
    weekStart: new DateOnly(2026, 12, 14),
    minFree: 2);

// 1. Saturday 10:00-14:00, 2 people
// 2. Friday   20:00-22:00, 2 people
```

### Design notes

- **A day is stored as one `int`.** Each of the 24 lowest bits is one hour, and 1 means free. That makes a day a single value to store and compare.
- **A window's people count is its lowest hourly count.** It never promises more people than are free at any hour in it.
- **The domain project has no dependencies.** The algorithm is plain C#, so its tests need no database or web server.

### Known limitations

- Availability is in whole hours.
- A plan that crosses midnight comes out as two windows, one per day.
- A window says how many people are free, not who, and they may not be the same people for the whole window.

## Run the tests

You need the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0).

```bash
git clone https://github.com/BfknR/FriendPlansApp.git
cd FriendPlansApp
dotnet test
```

## Roadmap

- [x] Availability algorithm: weekly schedules, exceptions, ranked time windows
- [ ] API for schedules, exceptions, groups and availability (ASP.NET Core Minimal APIs, EF Core, PostgreSQL)
- [ ] Client for Android, iOS and web (Flutter)
- [ ] Docker, CI with GitHub Actions, and deployment

## Repository layout

| Path | Contents |
| --- | --- |
| [`src/Domain`](src/Domain) | Availability logic in plain C# |
| [`tests/Domain.Tests`](tests/Domain.Tests) | xUnit tests for the domain |
| [`practice/sqlbolt`](practice/sqlbolt) | SQL exercises from [SQLBolt](https://sqlbolt.com), done in PostgreSQL |
| [`practice/MoviesApi`](practice/MoviesApi) | Practice CRUD API with Minimal APIs, EF Core and PostgreSQL |
| [`PROGRESS.md`](PROGRESS.md) | Learning log: what's done, what's next and open problems |

## License

[MIT](LICENSE)

namespace Domain.Tests;

public class WeeklyScheduleTests
{
    [Fact]
    public void ForDate_returns_the_hours_of_that_day_of_the_week()
    {
        WeeklySchedule schedule = new(Days: new()
        {
            [DayOfWeek.Friday] = DayAvailability.FromHours(19, 23),
        });

        Assert.Equal(DayAvailability.FromHours(19, 23), schedule.ForDate(new DateOnly(2026, 12, 18)));
    }

    [Fact]
    public void ForDate_is_busy_all_day_when_the_day_is_not_filled_in()
    {
        WeeklySchedule schedule = new(Days: new()
        {
            [DayOfWeek.Friday] = DayAvailability.FromHours(19, 23),
        });

        Assert.Equal(new DayAvailability(0), schedule.ForDate(new DateOnly(2026, 12, 14)));
    }
}
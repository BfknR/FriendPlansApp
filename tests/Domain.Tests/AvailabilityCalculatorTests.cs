namespace Domain.Tests;

public class AvailabilityCalculatorTests
{
    private static readonly DateOnly Friday = new(2026, 12, 18);
    private static readonly DateOnly Saturday = new(2026, 12, 19);

    [Fact]
    public void CountFree_counts_the_friends_free_at_each_hour()
    {
        DayAvailability day1 = DayAvailability.FromHours(19, 21);
        DayAvailability day2 = DayAvailability.FromHours(20, 22);
        DayAvailability day3 = DayAvailability.FromHours(19, 21);

        int[] counts = AvailabilityCalculator.CountFree([day1, day2, day3]);

        Assert.Equal(0, counts[18]);
        Assert.Equal(2, counts[19]);
        Assert.Equal(3, counts[20]);
        Assert.Equal(1, counts[21]);
    }
    [Fact]
    public void FindWindows_joins_hours_in_a_row()
    {
        int[] counts = new int[24];
        counts[19] = 2;
        counts[20] = 3;

        List<TimeWindow> windows = AvailabilityCalculator.FindWindows(Friday, counts, minFree: 2);

        Assert.Equal([new TimeWindow(Date: Friday, Start: 19, End: 21, People: 2)], windows);
    }

    [Fact]
    public void FindWindows_closes_a_window_at_midnight()
    {
        int[] counts = new int[24];
        counts[22] = 2;
        counts[23] = 2;

        List<TimeWindow> windows = AvailabilityCalculator.FindWindows(Friday, counts, minFree: 2);

        Assert.Equal([new TimeWindow(Date: Friday, Start: 22, End: 24, People: 2)], windows);
    }

    [Fact]
    public void FindWindows_throws_when_minFree_is_below_1()
    {
        Assert.Throws<ArgumentException>(() => AvailabilityCalculator.FindWindows(Friday, new int[24], minFree: 0));
    }

    [Fact]
    public void FindWindows_uses_the_lowest_count()
    {
        int[] counts = new int[24];
        counts[19] = 3;
        counts[20] = 2;

        List<TimeWindow> windows = AvailabilityCalculator.FindWindows(Friday, counts, minFree: 2);

        Assert.Equal([new TimeWindow(Date: Friday, Start: 19, End: 21, People: 2)], windows);
    }

    [Fact]
    public void RankWindows_puts_most_people_first_then_longest()
    {
        TimeWindow a = new(Date: Friday, Start: 10, End: 12, People: 2);
        TimeWindow b = new(Date: Friday, Start: 17, End: 18, People: 3);
        TimeWindow c = new(Date: Friday, Start: 19, End: 23, People: 2);

        List<TimeWindow> ranked = AvailabilityCalculator.RankWindows([a, b, c]);

        Assert.Equal([b, c, a], ranked);
    }

    [Fact]
    public void FindBestWindows_ranks_the_windows_of_the_whole_week()
    {
        WeeklySchedule daniSchedule = new(
            Days: new Dictionary<DayOfWeek, DayAvailability>()
            {
                [DayOfWeek.Friday] = DayAvailability.FromHours(19, 23),
                [DayOfWeek.Saturday] = DayAvailability.FromHours(10, 14),
            }
            );
        WeeklySchedule uriSchedule = new(
            Days: new Dictionary<DayOfWeek, DayAvailability>()
            {
                [DayOfWeek.Friday] = DayAvailability.FromHours(20, 22),
                [DayOfWeek.Saturday] = DayAvailability.FromHours(10, 14),
            }
            );

        List<TimeWindow> best = AvailabilityCalculator.FindBestWindows(
            [daniSchedule, uriSchedule],
            new DateOnly(2026, 12, 14),
            minFree: 2);

        Assert.Equal(
            expected: [
                new (Date: Saturday, Start: 10, End: 14, People: 2),
                new (Date: Friday, Start: 20, End: 22, People: 2)
            ],
            actual: best
        );
    }
}
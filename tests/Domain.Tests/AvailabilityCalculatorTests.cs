namespace Domain.Tests;

public class AvailabilityCalculatorTests
{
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

        List<TimeWindow> windows = AvailabilityCalculator.FindWindows(counts, minFree: 2);

        Assert.Equal([new TimeWindow(19, 21)], windows);
    }

    [Fact]
    public void FindWindows_closes_a_window_at_midnight()
    {
        int[] counts = new int[24];
        counts[22] = 2;
        counts[23] = 2;

        List<TimeWindow> windows = AvailabilityCalculator.FindWindows(counts, minFree: 2);

        Assert.Equal([new TimeWindow(22, 24)], windows);
    }
}
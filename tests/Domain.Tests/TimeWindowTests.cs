namespace Domain.Tests;

public class TimeWindowTests
{
    [Fact]
    public void Length_is_end_minus_start()
    {
        TimeWindow timeWindow = new(Date: new DateOnly(2026, 12, 18), Start: 19, End: 23, People: 2);

        Assert.Equal(4, timeWindow.Length);
    }
}

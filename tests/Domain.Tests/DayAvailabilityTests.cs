namespace Domain.Tests;

public class DayAvailabilityTests
{
    [Fact]
    public void IsFree_is_true_for_a_free_hour()
    {
        DayAvailability day = new(Mask: (1 << 19) | (1 << 20));
        Assert.True(day.IsFree(19));
    }
    [Fact]
    public void IsFree_is_false_for_a_busy_hour()
    {
        DayAvailability day = new(Mask: (1 << 19) | (1 << 20));
        Assert.False(day.IsFree(21));
    }
    [Fact]
    public void FromHours_includes_start_and_excludes_end()
    {
        DayAvailability day = DayAvailability.FromHours(19, 21);
        Assert.True(day.IsFree(19));
        Assert.True(day.IsFree(20));
        Assert.False(day.IsFree(21));
    }
    [Fact]
    public void FromHours_throws_when_end_is_before_start()
    {
        Assert.Throws<ArgumentException>(() => DayAvailability.FromHours(22, 2));
    }
    [Theory]
    [InlineData(19, 30)]
    [InlineData(-1, 5)]
    public void FromHours_throws_for_hours_outside_the_day(int start, int end)
    {
        Assert.Throws<ArgumentException>(() => DayAvailability.FromHours(start, end));
    }

    [Theory]
    [InlineData(0, true)]
    [InlineData((1 << 24) - 1, true)]
    [InlineData(1 << 24, false)]
    [InlineData(-1, false)]
    public void IsValidMask_accepts_only_the_24_hours(int mask, bool expected)
    {
        Assert.Equal(expected, DayAvailability.IsValidMask(mask));
    }
}
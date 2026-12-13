namespace Domain;

public record WeeklySchedule(Dictionary<DayOfWeek, DayAvailability> Days)
{
    public Dictionary<DateOnly, DayAvailability> Exceptions { get; init; } = [];

    public DayAvailability ForDate(DateOnly date)
    {
        if (Exceptions.ContainsKey(date))
            return Exceptions[date];
        if (Days.ContainsKey(date.DayOfWeek))
            return Days[date.DayOfWeek];
        else
            return new DayAvailability(0);
    }
};
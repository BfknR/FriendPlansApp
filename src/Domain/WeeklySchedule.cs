namespace Domain;

public record WeeklySchedule(Dictionary<DayOfWeek, DayAvailability> Days)
{
    public DayAvailability ForDate(DateOnly date)
    {
        if (Days.ContainsKey(date.DayOfWeek))
            return Days[date.DayOfWeek];
        else
            return new DayAvailability(0);
    }
};
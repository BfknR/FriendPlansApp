using Domain;

namespace Infrastructure;

public record WeeklyScheduleRow(
    int UserId,
    int Monday,
    int Tuesday,
    int Wednesday,
    int Thursday,
    int Friday,
    int Saturday,
    int Sunday
)
{
    public static WeeklyScheduleRow Empty(int userId)
    {
        return new(userId, 0, 0, 0, 0, 0, 0, 0);
    }

    public WeeklySchedule ToDomain(List<ScheduleExceptionRow> exceptions)
    {
        return new(
            new Dictionary<DayOfWeek, DayAvailability>()
            {
                [DayOfWeek.Monday] = new DayAvailability(Monday),
                [DayOfWeek.Tuesday] = new DayAvailability(Tuesday),
                [DayOfWeek.Wednesday] = new DayAvailability(Wednesday),
                [DayOfWeek.Thursday] = new DayAvailability(Thursday),
                [DayOfWeek.Friday] = new DayAvailability(Friday),
                [DayOfWeek.Saturday] = new DayAvailability(Saturday),
                [DayOfWeek.Sunday] = new DayAvailability(Sunday),
            }
        )
        {
            Exceptions = exceptions.ToDictionary(u => u.Date, u => new DayAvailability(u.Mask))
        };

    }
};
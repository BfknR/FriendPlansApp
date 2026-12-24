using Domain;
using Infrastructure;

namespace Api;

public record SaveScheduleRequest(
    int Monday,
    int Tuesday,
    int Wednesday,
    int Thursday,
    int Friday,
    int Saturday,
    int Sunday
)
{
    public WeeklyScheduleRow ToSchedule(int userId)
    {
        return new WeeklyScheduleRow(
            UserId: userId,
            Monday: Monday,
            Tuesday: Tuesday,
            Wednesday: Wednesday,
            Thursday: Thursday,
            Friday: Friday,
            Saturday: Saturday,
            Sunday: Sunday
        );
    }
    public bool IsValid()
    {
        int[] dayMasks = [Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday];
        return dayMasks.All(day => DayAvailability.IsValidMask(day));
    }
};
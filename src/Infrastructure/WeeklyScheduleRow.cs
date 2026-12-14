using Microsoft.EntityFrameworkCore;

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
};
namespace Domain;

public static class AvailabilityCalculator
{
    public static int[] CountFree(List<DayAvailability> days)
    {
        int[] counts = new int[24];

        for (int hour = 0; hour < 24; hour++)
        {
            foreach (DayAvailability day in days)
                if (day.IsFree(hour))
                {
                    counts[hour]++;
                }
        }

        return counts;
    }

    public static List<int[]> CountFreeForWeek(List<WeeklySchedule> schedules, DateOnly weekStart)
    {
        List<int[]> week = [];

        for (int i = 0; i < 7; i++)
        {
            DateOnly date = weekStart.AddDays(i);

            List<DayAvailability> availabilities = [];

            foreach (WeeklySchedule schedule in schedules)
                availabilities.Add(schedule.ForDate(date));

            int[] counts = CountFree(availabilities);

            week.Add(counts);
        }

        return week;
    }

    public static List<TimeWindow> FindBestWindows(List<WeeklySchedule> schedules, DateOnly weekStart, int minFree)
    {
        List<TimeWindow> windows = [];

        for (int i = 0; i < 7; i++)
        {
            DateOnly date = weekStart.AddDays(i);

            List<DayAvailability> availabilities = new List<DayAvailability>();

            foreach (WeeklySchedule schedule in schedules)
                availabilities.Add(schedule.ForDate(date));

            int[] counts = CountFree(availabilities);

            windows.AddRange(FindWindows(date, counts, minFree));
        }

        return RankWindows(windows);
    }

    public static List<TimeWindow> FindWindows(DateOnly date, int[] counts, int minFree)
    {
        if (minFree < 1)
            throw new ArgumentException("Minimum amount of people can't be lower than 1.");

        List<TimeWindow> resultWindows = [];
        int? openedAt = null;
        int people = 0;

        for (int i = 0; i < 24; i++)
        {
            if (counts[i] >= minFree && openedAt == null)
            {
                openedAt = i;
                people = counts[i];
            }
            else if (counts[i] < minFree && openedAt != null)
            {
                resultWindows.Add(new TimeWindow(Date: date, Start: openedAt.Value, End: i, People: people));
                openedAt = null;
            }
            else people = Math.Min(people, counts[i]);
        }

        if (openedAt != null)
            resultWindows.Add(new TimeWindow(Date: date, Start: openedAt.Value, End: 24, People: people));

        return resultWindows;
    }

    public static List<TimeWindow> RankWindows(List<TimeWindow> windows)
    {
        return windows.OrderByDescending(window => window.People).ThenByDescending(window => window.Length).ToList();
    }
}
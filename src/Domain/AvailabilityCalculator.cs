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

    public static List<TimeWindow> FindWindows(int[] counts, int minFree)
    {
        List<TimeWindow> resultWindows = new List<TimeWindow>();
        int? openedAt = null;

        for (int i = 0; i < 24; i++)
        {
            if (counts[i] >= minFree && openedAt == null) openedAt = i;
            else if (counts[i] < minFree && openedAt != null)
            {
                resultWindows.Add(new TimeWindow(openedAt.Value, i));
                openedAt = null;
            }
        }

        if (openedAt != null)
            resultWindows.Add(new TimeWindow(openedAt.Value, 24));

        return resultWindows;
    }
}
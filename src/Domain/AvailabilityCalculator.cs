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
        if (minFree < 1)
            throw new ArgumentException("Minimum amount of people can't be lower than 1.");

        List<TimeWindow> resultWindows = new List<TimeWindow>();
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
                resultWindows.Add(new TimeWindow(openedAt.Value, i, people));
                openedAt = null;
            }
            else people = Math.Min(people, counts[i]);
        }

        if (openedAt != null)
            resultWindows.Add(new TimeWindow(openedAt.Value, 24, people));

        return resultWindows;
    }
}
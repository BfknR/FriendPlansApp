namespace Domain;

public record DayAvailability(
    int Mask
)
{
    public bool IsFree(int hour) => (Mask & (1 << hour)) == 1 << hour;
    public static DayAvailability FromHours(int start, int end)
    {
        if (end < start)
            throw new ArgumentException("End hour can't be before start hour.");
        if (start < 0 || end > 24)
            throw new ArgumentException("Hours have to be from 0 to 24");
        int mask = 0;
        for (int i = start; (i < end); i++)
            mask |= (1 << i);
        return new(Mask: mask);
    }
    public static bool IsValidMask(int mask)
    {
        return mask < 1 << 24 && mask >= 0;
    }
}
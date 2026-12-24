namespace Domain;

/// <summary>
/// One day of availability, stored as 24 bits in one number.
/// Bit 0 is 00:00-01:00 and bit 23 is 23:00-00:00. 1 means free, 0 means busy.
/// </summary>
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
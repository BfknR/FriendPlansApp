namespace Domain;

public record TimeWindow(
    int Start,
    int End,
    int People
)
{
    public int Length => End - Start;
}

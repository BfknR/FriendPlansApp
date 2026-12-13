namespace Domain;

public record TimeWindow(
    DateOnly Date,
    int Start,
    int End,
    int People
)
{
    public int Length => End - Start;
}

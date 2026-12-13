namespace Domain;

public record TimeWindow(
    int Start,
    int End
)
{
    public int Length => End - Start;
}

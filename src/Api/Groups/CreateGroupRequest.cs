namespace Api;

public record CreateGroupRequest(string Name)
{
    public bool IsValid()
    {
        return !string.IsNullOrWhiteSpace(Name);
    }
};

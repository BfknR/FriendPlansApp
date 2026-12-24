namespace Api;

public record GroupDetailsResponse(int Id, string Name, List<GroupUserResponse> Members);

public record GroupUserResponse(int Id, string Name);
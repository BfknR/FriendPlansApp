using Infrastructure;

namespace Api;

public record GroupDetailsResponse(int Id, string Name, List<User> Members);
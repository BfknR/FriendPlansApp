/// A group with its members, from GET /groups/{id}.
class GroupDetails {
  const GroupDetails({
    required this.id,
    required this.name,
    required this.members,
  });

  factory GroupDetails.fromJson(Map<String, dynamic> json) => GroupDetails(
    id: json['id'] as int,
    name: json['name'] as String,
    members: [
      for (final member in json['members'] as List<dynamic>)
        Member.fromJson(member as Map<String, dynamic>),
    ],
  );

  final int id;
  final String name;
  final List<Member> members;
}

class Member {
  const Member({required this.id, required this.name});

  factory Member.fromJson(Map<String, dynamic> json) =>
      Member(id: json['id'] as int, name: json['name'] as String);

  final int id;
  final String name;
}

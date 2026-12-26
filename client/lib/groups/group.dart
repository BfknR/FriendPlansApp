class Group {
  const Group({
    required this.id,
    required this.name,
    required this.memberCount,
  });

  factory Group.fromJson(Map<String, dynamic> json) => Group(
    id: json['id'] as int,
    name: json['name'] as String,
    memberCount: json['memberCount'] as int,
  );

  final int id;
  final String name;
  final int memberCount;
}

class Group {
  const Group({required this.id, required this.name});

  factory Group.fromJson(Map<String, dynamic> json) =>
      Group(id: json['id'] as int, name: json['name'] as String);

  final int id;
  final String name;
}

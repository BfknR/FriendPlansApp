/// Lets anyone who has the code join a group, until it expires.
class Invite {
  const Invite({required this.code, required this.expiresAt});

  factory Invite.fromJson(Map<String, dynamic> json) => Invite(
    code: json['token'] as String,
    expiresAt: DateTime.parse(json['expiresAt'] as String),
  );

  final String code;

  /// In UTC, as the API sends it.
  final DateTime expiresAt;
}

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

/// Finds the invite code in [text], which can be the whole message or only the
/// code. Null if there isn't one.
String? findInviteCode(String text) {
  // 32 characters from 0 to 9 or A to F, not part of a longer word.
  final pattern = RegExp(r'\b[0-9A-F]{32}\b', caseSensitive: false);

  // The last one, because the message ends with the code.
  final code = pattern.allMatches(text).lastOrNull?.group(0);

  // The API compares capital letters.
  return code?.toUpperCase();
}

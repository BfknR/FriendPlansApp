import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/groups/invite.dart';

void main() {
  const code = '3F9A0C51D27B4E8896FA13B0C7D2E45A';

  test('finds the code on its own, with or without spaces around it', () {
    expect(findInviteCode(code), code);
    expect(findInviteCode('  $code\n'), code);
  });

  test('finds the code inside the whole message', () {
    const message =
        'Join "Climbing" on Friend Plans. Open the app, '
        'tap "Join a group" and paste this code: $code';

    expect(findInviteCode(message), code);
  });

  test('accepts lowercase letters', () {
    expect(findInviteCode(code.toLowerCase()), code);
  });

  test('is null when there is no complete code', () {
    expect(findInviteCode(''), isNull);
    expect(findInviteCode('Join "Climbing" on Friend Plans.'), isNull);
    expect(findInviteCode(code.substring(1)), isNull);
    expect(findInviteCode('${code}0'), isNull);
  });
}

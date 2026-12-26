import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/groups/group.dart';
import 'package:friend_plans/groups/group_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  /// Opens the group's screen and presses Invite.
  Future<void> openInvite(
    WidgetTester tester, {
    required http.Response answer,
  }) async {
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient(
        (request) async => request.url.path == '/groups/7/invites'
            ? answer
            : http.Response('{"id":7,"name":"Climbing","members":[]}', 200),
      ),
    );
    const group = Group(id: 7, name: 'Climbing', memberCount: 1);
    await tester.pumpWidget(
      MaterialApp(
        home: GroupScreen(api: api, group: group),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
  }

  testWidgets('copies a message with the group and the code', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );

    await openInvite(
      tester,
      answer: http.Response(
        '{"token":"3F9A","expiresAt":"2027-01-02T10:30:00Z"}',
        201,
      ),
    );
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();

    expect(copied, contains('"Climbing"'));
    expect(copied, endsWith('3F9A'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('Copied'), findsOneWidget);
  });

  testWidgets("can't copy when creating the invite fails", (tester) async {
    await openInvite(tester, answer: http.Response('', 500));

    expect(find.textContaining('The server answered 500'), findsOneWidget);
    final copy = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Copy'),
    );
    expect(copy.enabled, isFalse);
  });
}

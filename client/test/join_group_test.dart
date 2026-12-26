import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/groups/groups_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const goodCode = '3F9A0C51D27B4E8896FA13B0C7D2E45A';
  const expiredCode = '00000000000000000000000000000000';

  /// Opens the form over a fake server where only [goodCode] works.
  Future<void> openForm(WidgetTester tester) async {
    var joined = false;
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        switch (request.url.path) {
          case '/invites/$goodCode/accept':
            joined = true;
            return http.Response('{"groupId":7}', 200);
          case '/groups':
            return http.Response(
              joined ? '[{"id":7,"name":"Climbing","memberCount":2}]' : '[]',
              200,
            );
          default:
            return http.Response('"Invitation not found."', 404);
        }
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GroupsScreen(api: api, onLogOut: () {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join a group'));
    await tester.pumpAndSettle();
  }

  Future<void> paste(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  bool canJoin(WidgetTester tester) => tester
      .widget<TextButton>(find.widgetWithText(TextButton, 'Join'))
      .enabled;

  testWidgets('joins with the whole message and shows the group', (
    tester,
  ) async {
    await openForm(tester);
    await paste(tester, 'Join "Climbing". Paste this code: $goodCode');

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Climbing'), findsOneWidget);
  });

  testWidgets('says when there is no complete code', (tester) async {
    await openForm(tester);
    expect(canJoin(tester), isFalse);

    await paste(tester, goodCode.substring(1));

    expect(find.text("There's no complete code here."), findsOneWidget);
    expect(canJoin(tester), isFalse);
  });

  testWidgets('says when the invite has expired', (tester) async {
    await openForm(tester);
    await paste(tester, expiredCode);

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(
      find.text("This invite doesn't exist or has expired."),
      findsOneWidget,
    );
  });
}

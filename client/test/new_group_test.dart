import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/groups/groups_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  /// Opens the form over a fake server that starts with no groups.
  Future<void> openForm(WidgetTester tester, {bool fails = false}) async {
    final groups = <Map<String, dynamic>>[];
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        if (request.url.path != '/groups') return http.Response('', 500);
        if (request.method == 'GET') {
          return http.Response(jsonEncode(groups), 200);
        }
        if (fails) return http.Response('', 500);
        final name = (jsonDecode(request.body) as Map)['name'];
        groups.add({'id': 7, 'name': name, 'memberCount': 1});
        return http.Response(jsonEncode(groups.last), 201);
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GroupsScreen(api: api, onLogOut: () {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New group'));
    await tester.pumpAndSettle();
  }

  bool canCreate(WidgetTester tester) => tester
      .widget<TextButton>(find.widgetWithText(TextButton, 'Create'))
      .enabled;

  testWidgets('creates a group and shows it in the list', (tester) async {
    await openForm(tester);

    await tester.enterText(find.byType(TextField), '  Climbing ');
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Climbing'), findsOneWidget);
    expect(find.text('1 person'), findsOneWidget);
  });

  testWidgets("can't create a group without a name", (tester) async {
    await openForm(tester);
    expect(canCreate(tester), isFalse);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(canCreate(tester), isFalse);
  });

  testWidgets('keeps the form open when creating fails', (tester) async {
    await openForm(tester, fails: true);

    await tester.enterText(find.byType(TextField), 'Climbing');
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.textContaining('The server answered 500'), findsOneWidget);
    expect(find.text('Climbing'), findsOneWidget);
    expect(canCreate(tester), isTrue);
  });
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/groups/group_screen.dart';
import 'package:friend_plans/groups/groups_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late bool left;

  /// Opens a group from the list, and presses Leave group.
  Future<void> openLeave(
    WidgetTester tester, {
    required int members,
    int deleteStatus = 204,
  }) async {
    left = false;
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        if (request.method == 'DELETE') {
          expect(request.url.path, '/groups/7/members/me');
          left = deleteStatus == 204;
          return http.Response('', deleteStatus);
        }
        return switch (request.url.path) {
          '/groups' => http.Response(
            left ? '[]' : '[{"id":7,"name":"Climbing","memberCount":1}]',
            200,
          ),
          '/groups/7' => http.Response(
            jsonEncode({
              'id': 7,
              'name': 'Climbing',
              'members': [
                for (var id = 1; id <= members; id++)
                  {'id': id, 'name': 'Person $id'},
              ],
            }),
            200,
          ),
          _ => http.Response('', 404),
        };
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GroupsScreen(api: api, onLogOut: () {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Climbing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave group'));
    await tester.pumpAndSettle();
  }

  testWidgets('leaves and goes back to the list without the group', (
    tester,
  ) async {
    await openLeave(tester, members: 2);
    expect(find.textContaining('need an invite'), findsOneWidget);

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(left, isTrue);
    expect(find.byType(GroupScreen), findsNothing);
    expect(find.text('Climbing'), findsNothing);
  });

  testWidgets('warns the last member that the group is deleted', (
    tester,
  ) async {
    await openLeave(tester, members: 1);
    expect(find.textContaining('will be deleted'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(left, isFalse);
    expect(find.byType(GroupScreen), findsOneWidget);
  });

  testWidgets('stays on the group when leaving fails', (tester) async {
    await openLeave(tester, members: 2, deleteStatus: 500);

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(find.byType(GroupScreen), findsOneWidget);
    expect(find.textContaining('The server answered 500'), findsOneWidget);
  });
}

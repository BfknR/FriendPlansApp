import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/groups/group_screen.dart';
import 'package:friend_plans/main.dart';
import 'package:friend_plans/schedule/my_week_card.dart';
import 'package:friend_plans/schedule/week_grid.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Future<void> logIn(WidgetTester tester, MockClient server) async {
    final api = ApiClient(httpClient: server, baseUrl: 'http://test');
    await tester.pumpWidget(FriendPlansApp(api: api));
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
  }

  testWidgets('logs in and shows my groups, sending the token', (tester) async {
    await logIn(
      tester,
      MockClient((request) async {
        if (request.method == 'POST' && request.url.path == '/dev/token/1') {
          return http.Response('{"token":"abc"}', 200);
        }
        expect(request.headers['Authorization'], 'Bearer abc');
        if (request.url.path == '/me/schedule') return http.Response('', 500);
        expect(request.url.path, '/groups');
        return http.Response(
          '[{"id":2,"name":"Climbing","memberCount":6}]',
          200,
        );
      }),
    );

    expect(find.text('Climbing'), findsOneWidget);
    expect(find.text('6 people'), findsOneWidget);
  });

  testWidgets('stays on the login screen when the login fails', (tester) async {
    await logIn(tester, MockClient((_) async => http.Response('', 500)));

    expect(find.text('Log in'), findsOneWidget);
    expect(find.textContaining('The server answered 500'), findsOneWidget);
  });

  testWidgets('shows an error when the groups fail to load', (tester) async {
    await logIn(
      tester,
      MockClient((request) async {
        return request.method == 'POST'
            ? http.Response('{"token":"abc"}', 200)
            : http.Response('', 401);
      }),
    );

    expect(find.textContaining('The server answered 401'), findsOneWidget);
  });

  testWidgets('opens my schedule and switches an hour by tapping it', (
    tester,
  ) async {
    await logIn(
      tester,
      MockClient(
        (request) async => switch (request.url.path) {
          '/dev/token/1' => http.Response('{"token":"abc"}', 200),
          '/groups' => http.Response('[]', 200),
          '/me/schedule' => http.Response(
            '{"userId":1,"monday":0,"tuesday":0,"wednesday":0,"thursday":0,'
            '"friday":3670016,"saturday":0,"sunday":0}',
            200,
          ),
          _ => http.Response('', 404),
        },
      ),
    );

    await tester.tap(find.text('My usual week'));
    await tester.pumpAndSettle();

    WeekGrid grid() => tester.widget<WeekGrid>(find.byType(WeekGrid));
    expect(grid().schedule.isFree(4, 19), isTrue);

    // Monday at 09:00, twice: free, then busy again.
    await tester.tap(find.byKey(const ValueKey((0, 9))));
    await tester.pump();
    expect(grid().schedule.isFree(0, 9), isTrue);
    expect(grid().schedule.isFree(4, 19), isTrue);

    await tester.tap(find.byKey(const ValueKey((0, 9))));
    await tester.pump();
    expect(grid().schedule.isFree(0, 9), isFalse);
  });

  testWidgets('the week card shows the changes after saving', (tester) async {
    var saved =
        '{"userId":1,"monday":0,"tuesday":0,"wednesday":0,"thursday":0,'
        '"friday":0,"saturday":0,"sunday":0}';
    await logIn(
      tester,
      MockClient((request) async {
        if (request.method == 'PUT') saved = request.body;
        return switch (request.url.path) {
          '/dev/token/1' => http.Response('{"token":"abc"}', 200),
          '/groups' => http.Response('[]', 200),
          _ => http.Response(saved, 200),
        };
      }),
    );
    MyWeekCard card() => tester.widget<MyWeekCard>(find.byType(MyWeekCard));
    expect(card().schedule!.isFree(0, 9), isFalse);

    await tester.tap(find.text('My usual week'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey((0, 9))));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(card().schedule!.isFree(0, 9), isTrue);
  });

  testWidgets('tapping a group opens it with its members', (tester) async {
    await logIn(
      tester,
      MockClient(
        (request) async => switch (request.url.path) {
          '/dev/token/1' => http.Response('{"token":"abc"}', 200),
          '/groups' => http.Response(
            '[{"id":2,"name":"Climbing","memberCount":2},'
            '{"id":7,"name":"Football","memberCount":2}]',
            200,
          ),
          '/groups/7' => http.Response(
            '{"id":7,"name":"Football","members":['
            '{"id":1,"name":"Ana"},{"id":2,"name":"Marc"}]}',
            200,
          ),
          _ => http.Response('', 404),
        },
      ),
    );

    await tester.tap(find.text('Football'));
    await tester.pumpAndSettle();

    expect(find.byType(GroupScreen), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Marc'), findsOneWidget);
  });
}

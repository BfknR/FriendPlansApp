import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/schedule/schedule_screen.dart';
import 'package:friend_plans/schedule/week_grid.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _emptyWeek =
    '{"userId":1,"monday":0,"tuesday":0,"wednesday":0,"thursday":0,'
    '"friday":0,"saturday":0,"sunday":0}';

void main() {
  /// Opens the screen. [onSave] answers the PUT.
  Future<void> openScreen(
    WidgetTester tester, {
    required http.Response Function(http.Request request) onSave,
  }) async {
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient(
        (request) async => request.method == 'PUT'
            ? onSave(request)
            : http.Response(_emptyWeek, 200),
      ),
    );
    await tester.pumpWidget(MaterialApp(home: ScheduleScreen(api: api)));
    await tester.pumpAndSettle();
  }

  Future<void> tapMondayAt9(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey((0, 9))));
    await tester.pump();
  }

  bool canSave(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
      .enabled;

  testWidgets('saves the changes, and only when there are some', (
    tester,
  ) async {
    late Map<String, dynamic> sent;
    await openScreen(
      tester,
      onSave: (request) {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(request.body, 200);
      },
    );
    expect(canSave(tester), isFalse);

    await tapMondayAt9(tester);
    expect(canSave(tester), isTrue);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(sent['monday'], 1 << 9);
    expect(find.text('Saved'), findsOneWidget);
    expect(canSave(tester), isFalse);
  });

  testWidgets('keeps the changes when saving fails', (tester) async {
    await openScreen(tester, onSave: (_) => http.Response('', 500));

    await tapMondayAt9(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('The server answered 500'), findsOneWidget);
    final grid = tester.widget<WeekGrid>(find.byType(WeekGrid));
    expect(grid.schedule.isFree(0, 9), isTrue);
    expect(canSave(tester), isTrue);
  });

  group('going back', () {
    /// Opens the screen on top of another one, so there's a back arrow.
    Future<void> openOnTop(WidgetTester tester) async {
      final api = ApiClient(
        baseUrl: 'http://test',
        httpClient: MockClient((_) async => http.Response(_emptyWeek, 200)),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ScheduleScreen(api: api),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    testWidgets('leaves without asking when nothing changed', (tester) async {
      await openOnTop(tester);
      await goBack(tester);

      expect(find.byType(ScheduleScreen), findsNothing);
    });

    testWidgets('asks first when there are unsaved changes', (tester) async {
      await openOnTop(tester);
      await tapMondayAt9(tester);

      await goBack(tester);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      final grid = tester.widget<WeekGrid>(find.byType(WeekGrid));
      expect(grid.schedule.isFree(0, 9), isTrue);

      await goBack(tester);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(ScheduleScreen), findsNothing);
    });

    testWidgets('leaves without asking when a change was undone', (
      tester,
    ) async {
      await openOnTop(tester);
      await tapMondayAt9(tester);
      await tapMondayAt9(tester);
      expect(canSave(tester), isFalse);
      await goBack(tester);

      expect(find.byType(ScheduleScreen), findsNothing);
    });

    testWidgets('leaves without asking after saving', (tester) async {
      await openOnTop(tester);
      await tapMondayAt9(tester);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await goBack(tester);

      expect(find.byType(ScheduleScreen), findsNothing);
    });
  });
}

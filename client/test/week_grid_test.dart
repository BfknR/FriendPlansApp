import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/schedule/week_grid.dart';
import 'package:friend_plans/schedule/week_schedule.dart';

void main() {
  late WeekSchedule schedule;

  Future<void> showGrid(WidgetTester tester, List<int> masks) async {
    schedule = WeekSchedule(masks);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => WeekGrid(
              schedule: schedule,
              onChanged: (changed) => setState(() => schedule = changed),
            ),
          ),
        ),
      ),
    );
  }

  Offset cell(WidgetTester tester, int day, int hour) =>
      tester.getCenter(find.byKey(ValueKey((day, hour))));

  Future<TestGesture> hold(WidgetTester tester, Offset position) async {
    final gesture = await tester.startGesture(position);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    return gesture;
  }

  const from9To12 = 1 << 9 | 1 << 10 | 1 << 11;

  testWidgets('holding and dragging paints a block', (tester) async {
    await showGrid(tester, [0, 0, 0, 0, 0, 0, 0]);

    final gesture = await hold(tester, cell(tester, 0, 9));
    await gesture.moveTo(cell(tester, 2, 11));
    await gesture.up();
    await tester.pump();

    expect(schedule.masks, [from9To12, from9To12, from9To12, 0, 0, 0, 0]);
  });

  testWidgets('dragging back makes the block smaller again', (tester) async {
    await showGrid(tester, [0, 0, 0, 0, 0, 0, 0]);

    final gesture = await hold(tester, cell(tester, 0, 9));
    await gesture.moveTo(cell(tester, 4, 13));
    await tester.pump();
    await gesture.moveTo(cell(tester, 0, 11));
    await gesture.up();
    await tester.pump();

    expect(schedule.masks, [from9To12, 0, 0, 0, 0, 0, 0]);
  });

  testWidgets('erases when it starts on a free hour', (tester) async {
    await showGrid(tester, [from9To12, 0, 0, 0, 0, 0, 0]);

    final gesture = await hold(tester, cell(tester, 0, 10));
    await gesture.moveTo(cell(tester, 0, 11));
    await gesture.up();
    await tester.pump();

    expect(schedule.masks, [1 << 9, 0, 0, 0, 0, 0, 0]);
  });

  testWidgets('a drag without holding scrolls and paints nothing', (
    tester,
  ) async {
    await showGrid(tester, [0, 0, 0, 0, 0, 0, 0]);
    final before = cell(tester, 0, 10).dy;

    await tester.dragFrom(cell(tester, 0, 10), const Offset(0, 100));
    await tester.pumpAndSettle();

    expect(cell(tester, 0, 10).dy, greaterThan(before));
    expect(schedule.masks, [0, 0, 0, 0, 0, 0, 0]);
  });

  testWidgets('a mouse paints without holding', (tester) async {
    await showGrid(tester, [0, 0, 0, 0, 0, 0, 0]);

    final gesture = await tester.startGesture(
      cell(tester, 0, 9),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(cell(tester, 1, 11));
    await gesture.up();
    await tester.pump();

    expect(schedule.masks, [from9To12, from9To12, 0, 0, 0, 0, 0]);
  });

  testWidgets('a mouse click still switches one hour', (tester) async {
    await showGrid(tester, [0, 0, 0, 0, 0, 0, 0]);

    await tester.tapAt(cell(tester, 0, 9), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(schedule.masks, [1 << 9, 0, 0, 0, 0, 0, 0]);
  });

  testWidgets('draws consecutive hours as one block with its times', (
    tester,
  ) async {
    await showGrid(tester, [from9To12, 0, 0, 0, 0, 0, 0]);
    expect(find.text('9–12'), findsOneWidget);

    // Switching the hour in the middle leaves two blocks.
    await tester.tap(find.byKey(const ValueKey((0, 10))), warnIfMissed: false);
    await tester.pump();
    expect(find.text('9–10'), findsOneWidget);
    expect(find.text('11–12'), findsOneWidget);
  });
}

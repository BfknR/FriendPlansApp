import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/schedule/week_schedule.dart';

void main() {
  test('isFree reads the bit of that day and hour', () {
    // 3670016 has bits 19, 20 and 21 on: free on Friday from 19 to 22.
    const schedule = WeekSchedule([0, 0, 0, 0, 3670016, 0, 0]);

    expect(schedule.isFree(4, 18), isFalse);
    expect(schedule.isFree(4, 19), isTrue);
    expect(schedule.isFree(4, 21), isTrue);
    expect(schedule.isFree(4, 22), isFalse);
    expect(schedule.isFree(3, 19), isFalse);
  });

  test('toggle switches one hour and leaves the original as it was', () {
    const before = WeekSchedule([0, 0, 0, 0, 3670016, 0, 0]);

    final after = before.toggle(4, 19);

    expect(after.isFree(4, 19), isFalse);
    expect(after.isFree(4, 20), isTrue);
    expect(before.isFree(4, 19), isTrue);
    expect(after.toggle(4, 19).masks, before.masks);
  });

  group('paint', () {
    const empty = WeekSchedule([0, 0, 0, 0, 0, 0, 0]);
    const from18To21 = 1 << 18 | 1 << 19 | 1 << 20 | 1 << 21;

    test('sets the same hours on every day of the block', () {
      final painted = empty.paint(
        fromDay: 0,
        fromHour: 18,
        toDay: 4,
        toHour: 21,
        free: true,
      );

      expect(painted.masks, [
        from18To21,
        from18To21,
        from18To21,
        from18To21,
        from18To21,
        0,
        0,
      ]);
    });

    test('works in any direction', () {
      final painted = empty.paint(
        fromDay: 1,
        fromHour: 21,
        toDay: 0,
        toHour: 18,
        free: true,
      );

      expect(painted.masks, [from18To21, from18To21, 0, 0, 0, 0, 0]);
    });

    test('leaves hours alone if they already have that value', () {
      const schedule = WeekSchedule([1 << 19 | 1 << 8, 0, 0, 0, 0, 0, 0]);
      WeekSchedule paintMonday({required bool free}) => schedule.paint(
        fromDay: 0,
        fromHour: 18,
        toDay: 0,
        toHour: 21,
        free: free,
      );

      expect(paintMonday(free: true).masks[0], from18To21 | 1 << 8);
      expect(paintMonday(free: false).masks[0], 1 << 8);
    });
  });

  group('freeBlocks', () {
    const empty = WeekSchedule([0, 0, 0, 0, 0, 0, 0]);

    WeekSchedule free(WeekSchedule schedule, int from, int to) =>
        schedule.paint(
          fromDay: 0,
          fromHour: from,
          toDay: 0,
          toHour: to - 1,
          free: true,
        );

    test('joins consecutive hours and separates the others', () {
      final schedule = free(free(empty, 10, 14), 16, 20);

      expect(schedule.freeBlocks(0), [
        (start: 10, end: 14),
        (start: 16, end: 20),
      ]);
    });

    test('includes a block that lasts until midnight', () {
      expect(free(empty, 17, 24).freeBlocks(0), [(start: 17, end: 24)]);
    });

    test('is empty for a day with no free hours', () {
      expect(empty.freeBlocks(0), isEmpty);
    });
  });
}

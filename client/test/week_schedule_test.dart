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
}

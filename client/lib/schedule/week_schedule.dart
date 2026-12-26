import 'dart:math';

import 'package:flutter/foundation.dart';

/// My usual week: one number per day, with one bit per hour.
/// Bit 0 is 00:00-01:00. 1 means free, 0 means busy.
class WeekSchedule {
  const WeekSchedule(this.masks);

  factory WeekSchedule.fromJson(Map<String, dynamic> json) =>
      WeekSchedule([for (final day in _dayNames) json[day] as int]);

  /// Seven numbers, from Monday (0) to Sunday (6).
  final List<int> masks;

  // The names the API uses for each day.
  static const _dayNames = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  /// [day] goes from 0 (Monday) to 6, and [hour] from 0 to 23.
  bool isFree(int day, int hour) => masks[day] & (1 << hour) != 0;

  /// The free hours of a day, with consecutive ones joined into one block.
  /// The end isn't included: 18 to 22 means from 18:00 until 22:00.
  List<({int start, int end})> freeBlocks(int day) {
    final blocks = <({int start, int end})>[];
    int? start;

    for (var hour = 0; hour < 24; hour++) {
      if (isFree(day, hour)) {
        start ??= hour;
      } else if (start != null) {
        blocks.add((start: start, end: hour));
        start = null;
      }
    }

    // Still free at the end of the day.
    if (start != null) blocks.add((start: start, end: 24));
    return blocks;
  }

  /// A copy of this schedule with one hour switched between free and busy.
  WeekSchedule toggle(int day, int hour) {
    final newMasks = [...masks];
    newMasks[day] ^= 1 << hour;
    return WeekSchedule(newMasks);
  }

  /// A copy with a block of hours set to free or busy. The block goes from one
  /// corner to the opposite one, both included, in any direction.
  WeekSchedule paint({
    required int fromDay,
    required int fromHour,
    required int toDay,
    required int toHour,
    required bool free,
  }) {
    final newMasks = [...masks];
    for (var day = min(fromDay, toDay); day <= max(fromDay, toDay); day++) {
      for (
        var hour = min(fromHour, toHour);
        hour <= max(fromHour, toHour);
        hour++
      ) {
        if (isFree(day, hour) != free) newMasks[day] ^= 1 << hour;
      }
    }
    return WeekSchedule(newMasks);
  }

  bool hasSameHoursAs(WeekSchedule other) => listEquals(masks, other.masks);

  Map<String, dynamic> toJson() => {
    for (var i = 0; i < 7; i++) _dayNames[i]: masks[i],
  };
}

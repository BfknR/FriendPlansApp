import 'package:flutter/material.dart';

import 'week_schedule.dart';

/// A small preview of my usual week that opens the editor.
class MyWeekCard extends StatelessWidget {
  const MyWeekCard({super.key, required this.schedule, required this.onTap});

  /// Null while it loads, or if it couldn't be loaded.
  final WeekSchedule? schedule;
  final VoidCallback onTap;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _hourHeight = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.tertiary,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            spacing: 14,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'My usual week',
                      style: theme.appBarTheme.titleTextStyle?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                  ),
                  const Text(
                    'Edit',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  for (var day = 0; day < 7; day++)
                    Expanded(child: _buildDay(day, colors)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDay(int day, ColorScheme colors) {
    return Column(
      spacing: 6,
      children: [
        Container(
          height: 24 * _hourHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              for (final block in schedule?.freeBlocks(day) ?? const [])
                Positioned(
                  top: block.start * _hourHeight,
                  height: (block.end - block.start) * _hourHeight,
                  left: 0,
                  right: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.onTertiary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Text(_days[day], style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

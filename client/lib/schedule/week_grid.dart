import 'package:flutter/material.dart';

import 'week_schedule.dart';

/// Draws a week: one column per day, one row per hour.
class WeekGrid extends StatefulWidget {
  const WeekGrid({super.key, required this.schedule, required this.onTapHour});

  final WeekSchedule schedule;
  final void Function(int day, int hour) onTapHour;

  @override
  State<WeekGrid> createState() => _WeekGridState();
}

class _WeekGridState extends State<WeekGrid> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _rowHeight = 52.0;
  static const _hourWidth = 48.0;
  static const _firstVisibleHour = 8;

  final _scroll = ScrollController(
    initialScrollOffset: _firstVisibleHour * _rowHeight,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        // Only the hours scroll, so the day names are always visible.
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                for (var hour = 0; hour < 24; hour++) _buildHour(hour),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const SizedBox(width: _hourWidth),
          for (final day in _days) Expanded(child: Center(child: Text(day))),
        ],
      ),
    );
  }

  Widget _buildHour(int hour) {
    return SizedBox(
      height: _rowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _hourWidth,
            child: Text(
              '${hour.toString().padLeft(2, '0')}:00',
              textAlign: TextAlign.center,
            ),
          ),
          for (var day = 0; day < 7; day++)
            Expanded(child: _buildCell(day, hour)),
        ],
      ),
    );
  }

  Widget _buildCell(int day, int hour) {
    final colors = Theme.of(context).colorScheme;
    final isFree = widget.schedule.isFree(day, hour);

    return GestureDetector(
      key: ValueKey((day, hour)),
      onTap: () => widget.onTapHour(day, hour),
      child: Container(
        margin: const EdgeInsets.all(1),
        color: isFree ? colors.primary : colors.surfaceContainerHighest,
      ),
    );
  }
}

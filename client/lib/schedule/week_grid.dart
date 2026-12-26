import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'week_schedule.dart';

/// Draws a week: one column per day, one row per hour.
/// Tap an hour to switch it, or drag to paint a block. With a finger, hold
/// first: a normal drag scrolls.
class WeekGrid extends StatefulWidget {
  const WeekGrid({super.key, required this.schedule, required this.onChanged});

  final WeekSchedule schedule;

  /// Called with the new schedule after each tap and during a drag.
  final void Function(WeekSchedule schedule) onChanged;

  @override
  State<WeekGrid> createState() => _WeekGridState();
}

class _WeekGridState extends State<WeekGrid> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _rowHeight = 52.0;
  static const _hourWidth = 46.0;
  static const _firstVisibleHour = 8;

  final _scroll = ScrollController(
    initialScrollOffset: _firstVisibleHour * _rowHeight,
  );

  // The cell where the drag started, and the schedule at that moment.
  // Null if the drag didn't start on a cell.
  ({int day, int hour})? _dragStart;
  late WeekSchedule _beforeDrag;

  void _startDrag(Offset finger, double width) {
    // The hours on the left aren't cells.
    if (finger.dx < _hourWidth) {
      _dragStart = null;
      return;
    }
    _dragStart = _cellAt(finger, width);
    _beforeDrag = widget.schedule;
    _paintTo(finger, width);
  }

  void _paintTo(Offset finger, double width) {
    final start = _dragStart;
    if (start == null) return;

    final end = _cellAt(finger, width);
    widget.onChanged(
      _beforeDrag.paint(
        fromDay: start.day,
        fromHour: start.hour,
        toDay: end.day,
        toHour: end.hour,
        free: !_beforeDrag.isFree(start.day, start.hour),
      ),
    );
  }

  /// The cell under the finger, or the closest visible one if it's outside.
  ({int day, int hour}) _cellAt(Offset finger, double width) {
    final top = _scroll.offset;
    final bottom = top + _scroll.position.viewportDimension - 1;
    final y = finger.dy.clamp(top, bottom);

    final dayWidth = (width - _hourWidth) / 7;
    return (
      day: ((finger.dx - _hourWidth) / dayWidth).floor().clamp(0, 6),
      hour: (y / _rowHeight).floor().clamp(0, 23),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.only(right: 10),
      child: Column(
        children: [
          _buildHeader(),
          // Only the hours scroll, so the day names are always visible.
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              // Room for the bar at the bottom of some phones.
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => _buildDragArea(
                  width: constraints.maxWidth,
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          for (var hour = 0; hour < 24; hour++)
                            _buildHour(hour),
                        ],
                      ),
                      _buildBlocks(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDragArea({required double width, required Widget child}) {
    const mouse = {PointerDeviceKind.mouse};

    return GestureDetector(
      supportedDevices: PointerDeviceKind.values.toSet().difference(mouse),
      onLongPressStart: (details) => _startDrag(details.localPosition, width),
      onLongPressMoveUpdate: (details) =>
          _paintTo(details.localPosition, width),
      // A mouse scrolls with its wheel, so it can paint without holding.
      child: GestureDetector(
        supportedDevices: mouse,
        // Start on the cell that was pressed, not where the drag was noticed.
        dragStartBehavior: DragStartBehavior.down,
        onPanStart: (details) => _startDrag(details.localPosition, width),
        onPanUpdate: (details) => _paintTo(details.localPosition, width),
        child: child,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Row(
        children: [
          const SizedBox(width: _hourWidth),
          for (final day in _days)
            Expanded(
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }

  /// The hour on the left, and seven empty cells that can be tapped.
  Widget _buildHour(int hour) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: _rowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _hourWidth,
            child: Text(
              hour.toString().padLeft(2, '0'),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
          for (var day = 0; day < 7; day++)
            Expanded(
              child: GestureDetector(
                key: ValueKey((day, hour)),
                onTap: () =>
                    widget.onChanged(widget.schedule.toggle(day, hour)),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The free hours, drawn on top of the cells.
  Widget _buildBlocks() {
    return Positioned.fill(
      left: _hourWidth,
      // Taps and drags go through to the cells below.
      child: IgnorePointer(
        child: Row(
          children: [
            for (var day = 0; day < 7; day++)
              Expanded(
                child: Stack(
                  children: [
                    for (final block in widget.schedule.freeBlocks(day))
                      Positioned(
                        top: block.start * _rowHeight,
                        height: (block.end - block.start) * _rowHeight,
                        left: 0,
                        right: 0,
                        child: _buildBlock('${block.start}–${block.end}'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(String label) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.all(2),
      padding: const EdgeInsets.only(top: 8, left: 2, right: 2),
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(14),
      ),
      // Shrinks the text on very narrow phones.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: TextStyle(
            color: colors.onSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

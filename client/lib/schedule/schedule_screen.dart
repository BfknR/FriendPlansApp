import 'package:flutter/material.dart';

import '../api/api_client.dart';
import 'week_grid.dart';
import 'week_schedule.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late final Future<WeekSchedule> _loaded = _load();

  // Null until the first change.
  WeekSchedule? _edited;

  // What the API has: the schedule it sent, or the last one it accepted.
  WeekSchedule? _saved;

  bool _saving = false;

  bool get _hasChanges => _edited != null && !_edited!.hasSameHoursAs(_saved!);

  Future<WeekSchedule> _load() async {
    final schedule = await widget.api.getSchedule();
    _saved = schedule;
    return schedule;
  }

  Future<void> _save() async {
    final schedule = _edited!;
    setState(() => _saving = true);

    String message;
    try {
      await widget.api.saveSchedule(schedule);
      _saved = schedule;
      message = 'Saved';
    } catch (error) {
      message = "Couldn't save your schedule.\n$error";
    }

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard your changes?'),
        content: const Text("You haven't saved them yet."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    // Null if the dialog was closed by tapping outside it.
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: _buildPage(),
    );
  }

  Widget _buildPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My usual week'),
        actions: [
          TextButton(
            onPressed: _hasChanges && !_saving ? _save : null,
            child: const Text('Save'),
          ),
        ],
      ),
      body: FutureBuilder<WeekSchedule>(
        future: _loaded,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text("Couldn't load your schedule.\n${snapshot.error}"),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final schedule = _edited ?? snapshot.data!;
          return SafeArea(
            child: WeekGrid(
              schedule: schedule,
              onTapHour: (day, hour) =>
                  setState(() => _edited = schedule.toggle(day, hour)),
            ),
          );
        },
      ),
    );
  }
}

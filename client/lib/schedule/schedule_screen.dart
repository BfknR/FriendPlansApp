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
  late final Future<WeekSchedule> _schedule = widget.api.getSchedule();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My usual week')),
      body: FutureBuilder<WeekSchedule>(
        future: _schedule,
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
          return SafeArea(child: WeekGrid(schedule: snapshot.data!));
        },
      ),
    );
  }
}

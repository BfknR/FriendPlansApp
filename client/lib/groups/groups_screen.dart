import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../schedule/my_week_card.dart';
import '../schedule/schedule_screen.dart';
import '../schedule/week_schedule.dart';
import 'group.dart';
import 'group_card.dart';
import 'group_screen.dart';
import 'join_group_dialog.dart';
import 'new_group_dialog.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key, required this.api, required this.onLogOut});

  final ApiClient api;
  final VoidCallback onLogOut;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  // Stored here, not created in build(): build() runs many times,
  // and each run would send another request.
  late Future<List<Group>> _groups = widget.api.getGroups();
  late Future<WeekSchedule> _schedule = widget.api.getSchedule();

  void _reload() {
    setState(() {
      _groups = widget.api.getGroups();
      _schedule = widget.api.getSchedule();
    });
  }

  Future<void> _openSchedule() async {
    // Continues when that screen closes.
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ScheduleScreen(api: widget.api),
      ),
    );
    if (!mounted) return;
    setState(() {
      _schedule = widget.api.getSchedule();
    });
  }

  Future<void> _openGroup(Group group) async {
    final left = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (context) => GroupScreen(api: widget.api, group: group),
      ),
    );
    if (left != true || !mounted) return;
    setState(() {
      _groups = widget.api.getGroups();
    });
  }

  Future<void> _createGroup() async {
    final group = await showDialog<Group>(
      context: context,
      builder: (context) => NewGroupDialog(api: widget.api),
    );
    // Null if it was cancelled.
    if (group == null || !mounted) return;
    setState(() {
      _groups = widget.api.getGroups();
    });
  }

  Future<void> _joinGroup() async {
    final joined = await showDialog<bool>(
      context: context,
      builder: (context) => JoinGroupDialog(api: widget.api),
    );
    if (joined != true || !mounted) return;
    setState(() {
      _groups = widget.api.getGroups();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My groups'),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
          ),
          IconButton(
            onPressed: widget.onLogOut,
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          FutureBuilder<WeekSchedule>(
            future: _schedule,
            builder: (context, snapshot) =>
                MyWeekCard(schedule: snapshot.data, onTap: _openSchedule),
          ),
          const SizedBox(height: 20),
          _buildGroups(),
        ],
      ),
      // Always visible, below the list.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            FilledButton.icon(
              onPressed: _createGroup,
              icon: const Icon(Icons.add),
              label: const Text('New group'),
            ),
            TextButton(
              onPressed: _joinGroup,
              child: const Text('Join a group'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroups() {
    return FutureBuilder<List<Group>>(
      future: _groups,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Text("Couldn't load your groups.\n${snapshot.error}");
        }

        final groups = snapshot.data!;
        if (groups.isEmpty) {
          return const Text("You're not in any group yet.");
        }
        return Column(
          spacing: 10,
          children: [
            for (final group in groups)
              GroupCard(group: group, onTap: () => _openGroup(group)),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../schedule/schedule_screen.dart';
import 'group.dart';
import 'group_card.dart';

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

  void _reload() {
    setState(() {
      _groups = widget.api.getGroups();
    });
  }

  void _openSchedule() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ScheduleScreen(api: widget.api),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My groups'),
        actions: [
          IconButton(
            onPressed: _openSchedule,
            icon: const Icon(Icons.calendar_month),
            tooltip: 'My usual week',
          ),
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
      body: FutureBuilder<List<Group>>(
        future: _groups,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text("Couldn't load your groups.\n${snapshot.error}"),
              ),
            );
          }

          final groups = snapshot.data!;
          if (groups.isEmpty) {
            return const Center(child: Text("You're not in any group yet."));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            itemCount: groups.length,
            itemBuilder: (context, index) => GroupCard(group: groups[index]),
            separatorBuilder: (context, index) => const SizedBox(height: 10),
          );
        },
      ),
    );
  }
}

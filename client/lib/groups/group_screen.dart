import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../theme.dart';
import 'group.dart';
import 'group_details.dart';
import 'invite_dialog.dart';

/// Closes with true if I left the group.
class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key, required this.api, required this.group});

  final ApiClient api;

  /// From the list, so the name shows while the members load.
  final Group group;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  late final Future<GroupDetails> _details = widget.api.getGroup(
    widget.group.id,
  );

  bool _leaving = false;

  Future<void> _leave({required bool isLastMember}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Leave "${widget.group.name}"?'),
        content: Text(
          isLastMember
              ? "You're the only member, so the group will be deleted."
              : "You'll need an invite to come back.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _leaving = true);
    try {
      await widget.api.leaveGroup(widget.group.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _leaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't leave the group.\n$error")),
      );
    }
  }

  Future<void> _invite() async {
    final copied = await showDialog<bool>(
      context: context,
      builder: (context) => InviteDialog(api: widget.api, group: widget.group),
    );
    if (copied != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied. Now paste it in your chat.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      body: FutureBuilder<GroupDetails>(
        future: _details,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Text("Couldn't load the group.\n${snapshot.error}"),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final members = snapshot.data!.members;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              _buildMembers(members),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _leaving
                    ? null
                    : () => _leave(isLastMember: members.length == 1),
                child: const Text('Leave group'),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: FilledButton.icon(
          onPressed: _invite,
          icon: const Icon(Icons.person_add),
          label: const Text('Invite'),
        ),
      ),
    );
  }

  Widget _buildMembers(List<Member> members) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Text(
            'Members',
            style: theme.appBarTheme.titleTextStyle?.copyWith(fontSize: 20),
          ),
          for (final member in members) _buildMember(member),
        ],
      ),
    );
  }

  Widget _buildMember(Member member) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      spacing: 12,
      children: [
        CircleAvatar(
          backgroundColor: groupColors[member.id % groupColors.length],
          foregroundColor: colors.onSurface,
          child: ExcludeSemantics(
            child: Text(
              member.name.characters.take(1).toString().toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        Expanded(
          child: Text(member.name, style: const TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}

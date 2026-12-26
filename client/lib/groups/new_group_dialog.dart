import 'package:flutter/material.dart';

import '../api/api_client.dart';
import 'group.dart';

/// Asks for a name and creates the group. Closes with the new [Group],
/// or with null if it's cancelled.
class NewGroupDialog extends StatefulWidget {
  const NewGroupDialog({super.key, required this.api});

  final ApiClient api;

  @override
  State<NewGroupDialog> createState() => _NewGroupDialogState();
}

class _NewGroupDialogState extends State<NewGroupDialog> {
  final _name = TextEditingController();
  bool _creating = false;
  String? _error;

  bool get _canCreate => _name.text.trim().isNotEmpty && !_creating;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _creating = true;
      _error = null;
    });

    try {
      final group = await widget.api.createGroup(_name.text.trim());
      if (mounted) Navigator.of(context).pop(group);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = "Couldn't create the group.\n$error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New group'),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: 'Name',
          errorText: _error,
          errorMaxLines: 6,
        ),
        // Redraws, so the button is enabled once there's a name.
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          if (_canCreate) _create();
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _canCreate ? _create : null,
          child: const Text('Create'),
        ),
      ],
    );
  }
}

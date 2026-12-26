import 'package:flutter/material.dart';

import '../api/api_client.dart';
import 'invite.dart';

/// Asks for an invite and joins its group. Closes with true if it worked.
class JoinGroupDialog extends StatefulWidget {
  const JoinGroupDialog({super.key, required this.api});

  final ApiClient api;

  @override
  State<JoinGroupDialog> createState() => _JoinGroupDialogState();
}

class _JoinGroupDialogState extends State<JoinGroupDialog> {
  final _text = TextEditingController();
  bool _joining = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final isMissingCode =
        text.trim().isNotEmpty && findInviteCode(text) == null;
    setState(() {
      _error = isMissingCode ? "There's no complete code here." : null;
    });
  }

  Future<void> _join(String code) async {
    setState(() {
      _joining = true;
      _error = null;
    });

    try {
      await widget.api.acceptInvite(code);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final isUnknownCode = error is ApiException && error.statusCode == 404;
      setState(() {
        _joining = false;
        _error = isUnknownCode
            ? "This invite doesn't exist or has expired."
            : "Couldn't join the group.\n$error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = findInviteCode(_text.text);

    return AlertDialog(
      title: const Text('Join a group'),
      content: TextField(
        controller: _text,
        autofocus: true,
        minLines: 1,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: 'Paste your invite',
          errorText: _error,
          errorMaxLines: 6,
        ),
        onChanged: _onChanged,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: code == null || _joining ? null : () => _join(code),
          child: const Text('Join'),
        ),
      ],
    );
  }
}

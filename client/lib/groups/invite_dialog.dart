import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import 'group.dart';
import 'invite.dart';

/// Creates an invite and shows a message to share it. Closes with true if the
/// message was copied.
class InviteDialog extends StatefulWidget {
  const InviteDialog({super.key, required this.api, required this.group});

  final ApiClient api;
  final Group group;

  @override
  State<InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<InviteDialog> {
  late final Future<Invite> _invite = widget.api.createInvite(widget.group.id);

  String _messageFor(Invite invite) =>
      'Join "${widget.group.name}" on Friend Plans. '
      'Open the app, tap "Join a group" and paste this code: ${invite.code}';

  Future<void> _copy(Invite invite) async {
    await Clipboard.setData(ClipboardData(text: _messageFor(invite)));
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Invite>(
      future: _invite,
      builder: (context, snapshot) {
        final invite = snapshot.data;

        return AlertDialog(
          title: const Text('Invite people'),
          content: snapshot.hasError
              ? Text("Couldn't create the invite.\n${snapshot.error}")
              : invite == null
              ? const SizedBox(
                  height: 80,
                  child: Center(child: CircularProgressIndicator()),
                )
              : _buildInvite(invite),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: invite == null ? null : () => _copy(invite),
              child: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInvite(Invite invite) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(_messageFor(invite)),
        ),
        Text(
          'Several people can use it, until ${_formatExpiry(invite)}.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  /// The day and time where this phone is, such as "Sat, Jan 2, 11:30".
  String _formatExpiry(Invite invite) {
    final local = invite.expiresAt.toLocal();
    final format = MaterialLocalizations.of(context);
    final time = format.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: true,
    );
    return '${format.formatMediumDate(local)}, $time';
  }
}

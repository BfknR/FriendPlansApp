import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';

/// Temporary: Google sign-in will replace it.
class DevLoginScreen extends StatefulWidget {
  const DevLoginScreen({
    super.key,
    required this.api,
    required this.onLoggedIn,
  });

  final ApiClient api;
  final VoidCallback onLoggedIn;

  @override
  State<DevLoginScreen> createState() => _DevLoginScreenState();
}

class _DevLoginScreenState extends State<DevLoginScreen> {
  final _userId = TextEditingController(text: '1');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userId.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final userId = int.tryParse(_userId.text);
    if (userId == null) {
      setState(() => _error = 'Enter a user id.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.api.devLogin(userId);
      // The screen may have closed during the await.
      if (mounted) widget.onLoggedIn();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = "Couldn't log in.\n$error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Friend Plans')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _userId,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'User id (development only)',
                    border: const OutlineInputBorder(),
                    errorText: _error,
                    errorMaxLines: 6,
                  ),
                  onSubmitted: (_) => _loading ? null : _logIn(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loading ? null : _logIn,
                  child: Text(_loading ? 'Logging in...' : 'Log in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

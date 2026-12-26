import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'auth/dev_login_screen.dart';
import 'groups/groups_screen.dart';

void main() => runApp(FriendPlansApp(api: ApiClient()));

class FriendPlansApp extends StatefulWidget {
  const FriendPlansApp({super.key, required this.api});

  // Passed in so tests can use a fake server.
  final ApiClient api;

  @override
  State<FriendPlansApp> createState() => _FriendPlansAppState();
}

class _FriendPlansAppState extends State<FriendPlansApp> {
  bool _loggedIn = false;

  void _logOut() {
    widget.api.logOut();
    setState(() => _loggedIn = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Friend Plans',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: _loggedIn
          ? GroupsScreen(api: widget.api, onLogOut: _logOut)
          : DevLoginScreen(
              api: widget.api,
              onLoggedIn: () => setState(() => _loggedIn = true),
            ),
    );
  }
}

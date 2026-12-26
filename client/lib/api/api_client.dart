import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../groups/group.dart';
import '../groups/group_details.dart';
import '../groups/invite.dart';
import '../schedule/week_schedule.dart';

/// The API answered, but not with a success status.
class ApiException implements Exception {
  ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'The server answered $statusCode. $body'.trim();
}

/// The only class that knows about URLs, headers and JSON.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _http = httpClient ?? http.Client(),
      _baseUrl = baseUrl ?? _defaultBaseUrl;

  final http.Client _http;
  final String _baseUrl;

  // Only kept in memory: closing the app logs out.
  String? _token;

  // Override with: flutter run --dart-define=API_URL=http://192.168.1.20:5153
  static const _urlFromBuild = String.fromEnvironment('API_URL');

  static String get _defaultBaseUrl {
    if (_urlFromBuild.isNotEmpty) return _urlFromBuild;

    // In the Android emulator, "localhost" is the emulator itself.
    // 10.0.2.2 is its address for the computer it runs on.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5153';
    }
    return 'http://localhost:5153';
  }

  /// Logs in as any user id. The endpoint only exists in Development.
  Future<void> devLogin(int userId) async {
    final response = await _http.post(Uri.parse('$_baseUrl/dev/token/$userId'));
    final json = _decode(response) as Map<String, dynamic>;
    _token = json['token'] as String;
  }

  void logOut() => _token = null;

  Future<List<Group>> getGroups() async {
    final response = await _http.get(
      Uri.parse('$_baseUrl/groups'),
      headers: _authHeaders,
    );
    final json = _decode(response) as List<dynamic>;
    return [
      for (final item in json) Group.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<GroupDetails> getGroup(int id) async {
    final response = await _http.get(
      Uri.parse('$_baseUrl/groups/$id'),
      headers: _authHeaders,
    );
    final json = _decode(response) as Map<String, dynamic>;
    return GroupDetails.fromJson(json);
  }

  /// Creates a group with me as its only member, and returns it.
  Future<Group> createGroup(String name) async {
    final response = await _http.post(
      Uri.parse('$_baseUrl/groups'),
      headers: {..._authHeaders, 'Content-Type': 'application/json'},
      body: jsonEncode({'name': name}),
    );
    final json = _decode(response) as Map<String, dynamic>;
    return Group.fromJson(json);
  }

  Future<Invite> createInvite(int groupId) async {
    final response = await _http.post(
      Uri.parse('$_baseUrl/groups/$groupId/invites'),
      headers: _authHeaders,
    );
    final json = _decode(response) as Map<String, dynamic>;
    return Invite.fromJson(json);
  }

  /// Joins the group of an invite. Throws a 404 if it doesn't exist or has
  /// expired.
  Future<void> acceptInvite(String code) async {
    final response = await _http.post(
      Uri.parse('$_baseUrl/invites/$code/accept'),
      headers: _authHeaders,
    );
    _decode(response);
  }

  /// If I'm the last member, the API deletes the group too.
  Future<void> leaveGroup(int groupId) async {
    final response = await _http.delete(
      Uri.parse('$_baseUrl/groups/$groupId/members/me'),
      headers: _authHeaders,
    );
    _checkStatus(response);
  }

  Future<WeekSchedule> getSchedule() async {
    final response = await _http.get(
      Uri.parse('$_baseUrl/me/schedule'),
      headers: _authHeaders,
    );
    final json = _decode(response) as Map<String, dynamic>;
    return WeekSchedule.fromJson(json);
  }

  Future<void> saveSchedule(WeekSchedule schedule) async {
    final response = await _http.put(
      Uri.parse('$_baseUrl/me/schedule'),
      headers: {..._authHeaders, 'Content-Type': 'application/json'},
      body: jsonEncode(schedule.toJson()),
    );
    _decode(response);
  }

  Map<String, String> get _authHeaders => {'Authorization': 'Bearer $_token'};

  // The http package doesn't throw on 4xx or 5xx, so it's checked here.
  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  // Not for a 204: it has no body to decode.
  Object? _decode(http.Response response) {
    _checkStatus(response);
    return jsonDecode(response.body);
  }
}

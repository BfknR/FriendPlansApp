import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:friend_plans/schedule/week_schedule.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('saves the schedule as JSON, with each day under its name', () async {
    late http.Request sent;
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        sent = request;
        return http.Response(request.body, 200);
      }),
    );

    await api.saveSchedule(const WeekSchedule([1, 2, 3, 4, 5, 6, 7]));

    expect(sent.method, 'PUT');
    expect(sent.url.path, '/me/schedule');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), {
      'monday': 1,
      'tuesday': 2,
      'wednesday': 3,
      'thursday': 4,
      'friday': 5,
      'saturday': 6,
      'sunday': 7,
    });
  });
}

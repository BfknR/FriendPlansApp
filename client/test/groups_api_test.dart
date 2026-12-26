import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:friend_plans/api/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('creates a group and reads the one the API returns', () async {
    late http.Request sent;
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        sent = request;
        return http.Response('{"id":7,"name":"Climbing","memberCount":1}', 201);
      }),
    );

    final group = await api.createGroup('Climbing');

    expect(sent.method, 'POST');
    expect(sent.url.path, '/groups');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), {'name': 'Climbing'});
    expect(group.id, 7);
    expect(group.name, 'Climbing');
    expect(group.memberCount, 1);
  });

  test('reads a group with its members', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        expect(request.url.path, '/groups/7');
        return http.Response(
          '{"id":7,"name":"Climbing","members":['
          '{"id":1,"name":"Ana"},{"id":2,"name":"Marc"}]}',
          200,
        );
      }),
    );

    final group = await api.getGroup(7);

    expect(group.name, 'Climbing');
    expect([for (final member in group.members) member.name], ['Ana', 'Marc']);
  });
}

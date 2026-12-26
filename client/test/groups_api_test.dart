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

  test('creates an invite and reads its code and expiry date', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/groups/7/invites');
        // .NET writes seven decimals in the seconds.
        return http.Response(
          '{"token":"3F9A","expiresAt":"2027-01-02T10:30:00.1234567Z"}',
          201,
        );
      }),
    );

    final invite = await api.createInvite(7);

    expect(invite.code, '3F9A');
    expect(invite.expiresAt.isUtc, isTrue);
    expect(invite.expiresAt.day, 2);
    expect(invite.expiresAt.hour, 10);
  });
}

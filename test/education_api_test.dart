import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

void main() {
  const sample = Education(institution: 'UI', startYear: 2025);

  test('JSON uses snake_case, nullable end year and read-only fields', () {
    final json = sample.toJson();
    expect(json['start_year'], 2025);
    expect(json['end_year'], isNull);
    expect(json.containsKey('id'), isFalse);
    expect(json.containsKey('star_count'), isFalse);
    expect(json.containsKey('is_starred'), isFalse);
    final result = Education.fromJson({
      'institution': 'UI',
      'start_year': 2025,
    });
    expect(result.program, '');
    expect(result.starCount, 0);
    expect(result.isStarred, isFalse);
  });

  test('GET education is public and parses the response', () async {
    final client = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/education/');
        expect(request.headers['authorization'], isNull);
        return http.Response(
          jsonEncode([
            {...sample.toJson(), 'id': 'edu-1', 'star_count': 3},
          ]),
          200,
        );
      }),
    );
    addTearDown(client.close);
    final result = await client.getEducations();
    expect(result.single.id, 'edu-1');
    expect(result.single.starCount, 3);
  });

  test('POST education sends token and parses created entry', () async {
    final client = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/education/');
        expect(request.headers['authorization'], 'Token test-token');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['start_year'], 2025);
        expect(body.containsKey('id'), isFalse);
        return http.Response(jsonEncode({...body, 'id': 'new-id'}), 201);
      }),
    );
    addTearDown(client.close);
    final result = await client.createEducation(sample, token: 'test-token');
    expect(result.id, 'new-id');
  });

  for (final status in [400, 401, 403, 500]) {
    test('POST education propagates status $status', () async {
      final client = ApiClient(
        client: MockClient((_) async {
          return http.Response('{"detail":"error"}', status);
        }),
      );
      addTearDown(client.close);
      await expectLater(
        client.createEducation(sample, token: 'expired'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', status),
        ),
      );
    });
  }

  test('clearSession clears an invalid token without network access', () {
    final client = ApiClient(
      client: MockClient((_) async {
        fail('No request should be made');
      }),
    );
    addTearDown(client.close);
    final auth = AuthState(client, initialToken: 'expired');
    addTearDown(auth.dispose);
    auth.clearSession();
    expect(auth.token, isNull);
    expect(auth.isLoggedIn, isFalse);
  });
}

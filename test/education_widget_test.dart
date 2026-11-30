import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'tester');
  await tester.enterText(find.byType(TextFormField).at(1), 'password');
  await tapText(tester, 'Login');
}

void main() {
  testWidgets('Public education list supports retry and detail', (
    tester,
  ) async {
    var calls = 0;
    final client = ApiClient(
      client: MockClient((request) async {
        expect(request.headers['authorization'], isNull);
        calls++;
        if (calls == 1) return http.Response('error', 500);
        if (calls == 2) return http.Response('[]', 200);
        return http.Response(
          '[{"id":"1","institution":"UI","start_year":2025}]',
          200,
        );
      }),
    );
    addTearDown(client.close);
    await tester.pumpWidget(MyApp(apiClient: client));
    await tapText(tester, 'Lihat Edukasi');
    expect(find.text('Gagal mengambil data edukasi.'), findsOneWidget);
    await tapText(tester, 'Retry');
    expect(find.text('Belum ada edukasi.'), findsOneWidget);
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    await tapText(tester, 'UI');
    expect(find.text('Detail Edukasi'), findsOneWidget);
  });

  testWidgets('Guest login, validation, save and list refresh', (
    tester,
  ) async {
    Map<String, dynamic>? created;
    final client = ApiClient(
      client: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/') {
          return http.Response('{"token":"test-token"}', 200);
        }
        expect(request.url.path, '/api/v1/education/');
        if (request.method == 'GET') {
          return http.Response(jsonEncode([if (created != null) created]), 200);
        }
        expect(request.headers['authorization'], 'Token test-token');
        created = {
          ...jsonDecode(request.body) as Map<String, dynamic>,
          'id': '1',
        };
        return http.Response(jsonEncode(created), 201);
      }),
    );
    addTearDown(client.close);
    await tester.pumpWidget(MyApp(apiClient: client));
    await tapText(tester, 'Lihat Edukasi');
    await tapText(tester, 'Tambah Edukasi');
    expect(find.text('Login MyPortofolio'), findsOneWidget);
    await login(tester);
    expect(find.text('Informasi Pendidikan'), findsOneWidget);
    await tapText(tester, 'Simpan');
    expect(find.text('Nama institusi tidak boleh kosong!'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Universitas Testing');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), '2025');
    await tapText(tester, 'Simpan');
    expect(find.text('Daftar Edukasi'), findsOneWidget);
    expect(find.text('Universitas Testing'), findsOneWidget);
    expect(created?['end_year'], isNull);
  });

  testWidgets('Expired token prompts login again', (tester) async {
    var logins = 0;
    final client = ApiClient(
      client: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/') {
          logins++;
          return http.Response('{"token":"token-$logins"}', 200);
        }
        return http.Response('{"detail":"Invalid token"}', 401);
      }),
    );
    addTearDown(client.close);
    await tester.pumpWidget(MyApp(apiClient: client));
    await tapText(tester, 'Tambah Edukasi');
    await login(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'UI');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), '2025');
    await tapText(tester, 'Simpan');
    expect(find.text('Login MyPortofolio'), findsOneWidget);
    await login(tester);
    expect(logins, 2);
    expect(find.text('UI'), findsOneWidget);
  });

  testWidgets('Drawer opens public education list', (tester) async {
    final client = ApiClient(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    addTearDown(client.close);
    await tester.pumpWidget(MyApp(apiClient: client));
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tapText(tester, 'View Education');
    expect(find.text('Daftar Edukasi'), findsOneWidget);
  });
}

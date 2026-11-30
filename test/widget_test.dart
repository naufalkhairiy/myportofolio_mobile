import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  // TEST 1: Identitas pemilik portofolio
  testWidgets('Menampilkan identitas pemilik portofolio', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('2506621850'), findsOneWidget);
    expect(find.text('Naufal Khairiy Zulkarnain Sormin'), findsOneWidget);
    expect(find.text('PBP D'), findsOneWidget);
  });

  // TEST 2: Lima tombol aksi tersedia
  testWidgets('Menampilkan lima tombol aksi', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Lihat Proyek'), findsOneWidget);
    expect(find.text('Tambah Proyek'), findsOneWidget);
    expect(find.text('Tambah Edukasi'), findsOneWidget);
    expect(find.text('Lihat Edukasi'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  // TEST 3: Warna kartu aksi sesuai
  testWidgets('Tombol aksi mempunyai warna yang sesuai', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final cards = tester.widgetList<ItemCard>(find.byType(ItemCard)).toList();

    expect(cards.length, 5);
    expect(cards[0].item.color, Colors.blue);
    expect(cards[1].item.color, Colors.green);
    expect(cards[2].item.color, Colors.orange);
    expect(cards[3].item.color, Colors.teal);
    expect(cards[4].item.color, Colors.red);
  });

  // TEST 4: SnackBar tombol Lihat Proyek
  testWidgets('Tombol Lihat Proyek menampilkan data API', (
    WidgetTester tester,
  ) async {
    final client = ApiClient(
      client: MockClient((request) async {
        return http.Response(
          '''
          [
            {
              "id": "project-1",
              "title": "Proyek Testing",
              "description": "Deskripsi proyek testing",
              "tech_stack": "Django dan Flutter",
              "project_url": "https://example.com",
              "project_image_url": ""
            }
          ]
          ''',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    addTearDown(client.close);

    await tester.pumpWidget(MyApp(apiClient: client));

    await tester.ensureVisible(find.text('Lihat Proyek'));
    await tester.tap(find.text('Lihat Proyek'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Proyek'), findsOneWidget);
    expect(find.text('Proyek Testing'), findsOneWidget);
    expect(find.text('Django dan Flutter'), findsOneWidget);

    await tester.tap(find.text('Proyek Testing'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Proyek'), findsOneWidget);
    expect(find.text('Deskripsi proyek testing'), findsOneWidget);
    expect(find.text('https://example.com'), findsOneWidget);
  });
  // TEST 5: Dialog informasi aplikasi
  testWidgets('Dialog informasi dapat dibuka dan ditutup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byIcon(Icons.info_outline), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });

}

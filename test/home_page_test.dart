import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klasikmotor_3011/pages/home_page.dart';
import 'package:klasikmotor_3011/providers/favorites_provider.dart';
import 'package:klasikmotor_3011/providers/motorcycle_provider.dart';
import 'package:klasikmotor_3011/services/database_service.dart';
import 'package:klasikmotor_3011/services/wikipedia_service.dart';
import 'package:klasikmotor_3011/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Widget test HomePage (W8) dengan service palsu (MockClient):
/// tidak memakai jaringan asli dan tidak memakai Firebase.
void main() {
  final sampleJson = File('test/fixtures/search_sample.json')
      .readAsStringSync();

  /// Membungkus HomePage dengan provider yang dibutuhkan.
  /// Ukuran layar ponsel (390 x 844 dp) agar tata letak sama seperti di HP.
  void usePhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Widget buildTestApp(http.Client client) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MotorcycleProvider(WikipediaService(client: client)),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(DatabaseService()),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const HomePage()),
    );
  }

  testWidgets('menampilkan data dari API: sorotan dan kartu katalog', (
    tester,
  ) async {
    usePhoneScreen(tester);
    final client = MockClient((_) async => http.Response(sampleJson, 200));

    await tester.pumpWidget(buildTestApp(client));
    await tester.pumpAndSettle();

    expect(find.text('SOROTAN ARSIP'), findsOneWidget);
    expect(find.text('2 MOTOR · SEMUA'), findsOneWidget);
    expect(
      find.text('Royal Enfield'),
      findsOneWidget,
    ); // item pertama = sorotan
    expect(find.text('Cyprus Classic Motorcycle Museum'), findsOneWidget);
    // Halaman "List_of..." dan artikel tanpa foto dibuang oleh service.
    expect(
      find.text('List of motor scooter manufacturers and brands'),
      findsNothing,
    );
    expect(find.text('Greeves (motorcycles)'), findsNothing);
  });

  testWidgets('error → tombol COBA LAGI → data tampil', (tester) async {
    usePhoneScreen(tester);
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      // Request pertama gagal, request kedua berhasil.
      return calls == 1
          ? http.Response('error', 500)
          : http.Response(sampleJson, 200);
    });

    await tester.pumpWidget(buildTestApp(client));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat data (kode 500).'), findsOneWidget);

    await tester.tap(find.text('COBA LAGI'));
    await tester.pumpAndSettle();

    expect(find.text('Royal Enfield'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('pencarian tanpa hasil menyebut kata kunci', (tester) async {
    usePhoneScreen(tester);
    final client = MockClient((request) async {
      final query = request.url.queryParameters['q'] ?? '';
      // Katalog awal berisi data, pencarian "zzz" kosong.
      return query.startsWith('zzz')
          ? http.Response('{"pages":[]}', 200)
          : http.Response(sampleJson, 200);
    });

    await tester.pumpWidget(buildTestApp(client));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 600)); // lewati debounce
    await tester.pumpAndSettle();

    expect(find.text('Arsip kosong.'), findsOneWidget);
    expect(find.textContaining('"zzz"'), findsOneWidget);
  });
}

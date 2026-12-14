import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klasikmotor_3011/models/motorcycle.dart';
import 'package:klasikmotor_3011/providers/favorites_provider.dart';
import 'package:klasikmotor_3011/providers/motorcycle_provider.dart';
import 'package:klasikmotor_3011/providers/theme_provider.dart';
import 'package:klasikmotor_3011/services/database_service.dart';
import 'package:klasikmotor_3011/services/preferences_service.dart';
import 'package:klasikmotor_3011/services/wikipedia_service.dart';
import 'package:material_ui/material_ui.dart';

/// Fake = pengganti sederhana yang menyimpan data di memori (List/Map),
/// bukan di SQLite atau shared_preferences asli. Dengan `implements`,
/// fake wajib punya method yang sama persis dengan service aslinya.
class FakeDatabaseService implements DatabaseService {
  final Map<String, List<Motorcycle>> rows = {};

  @override
  Future<List<Motorcycle>> getFavorites(String uid) async =>
      List.of(rows[uid] ?? []);

  @override
  Future<void> addFavorite(String uid, Motorcycle motorcycle) async {
    rows.putIfAbsent(uid, () => []).insert(0, motorcycle);
  }

  @override
  Future<void> removeFavorite(String uid, String pageKey) async {
    rows[uid]?.removeWhere((m) => m.key == pageKey);
  }

  @override
  Future<void> removeAllFavorites(String uid) async {
    rows[uid]?.clear();
  }
}

class FakePreferencesService implements PreferencesService {
  String? savedTheme;

  @override
  Future<String?> getThemeMode() async => savedTheme;

  @override
  Future<void> setThemeMode(String value) async => savedTheme = value;
}

const royalEnfield = Motorcycle(
  pageId: 18187125,
  key: 'Royal_Enfield',
  title: 'Royal Enfield',
  excerpt: 'Indian motorcycle manufacturer',
);

void main() {
  group('FavoritesProvider', () {
    test('toggle menambah lalu menghapus, dan tersimpan di database', () async {
      final db = FakeDatabaseService();
      final provider = FavoritesProvider(db);
      await provider.loadFor('user-a');

      await provider.toggle(royalEnfield);
      expect(provider.isFavorite('Royal_Enfield'), isTrue);
      expect(db.rows['user-a']!.length, 1);

      await provider.toggle(royalEnfield);
      expect(provider.isFavorite('Royal_Enfield'), isFalse);
      expect(db.rows['user-a'], isEmpty);
    });

    test('favorit tiap akun terpisah, dan clear() saat logout', () async {
      final db = FakeDatabaseService();
      final provider = FavoritesProvider(db);

      await provider.loadFor('user-a');
      await provider.add(royalEnfield);

      provider.clear();
      await provider.loadFor('user-b');
      expect(provider.favorites, isEmpty);

      provider.clear();
      await provider.loadFor('user-a');
      expect(provider.favorites.single.key, 'Royal_Enfield');
    });

    test('memberi tahu listener (UI) setiap ada perubahan', () async {
      final provider = FavoritesProvider(FakeDatabaseService());
      await provider.loadFor('user-a');
      var notified = 0;
      provider.addListener(() => notified++);

      await provider.add(royalEnfield);
      await provider.remove('Royal_Enfield');

      expect(notified, 2);
    });

    test('toggleSort mengurutkan A–Z lalu kembali ke terbaru', () async {
      const bsa = Motorcycle(
        pageId: 2,
        key: 'BSA_Gold_Star',
        title: 'BSA Gold Star',
        excerpt: '',
      );
      final provider = FavoritesProvider(FakeDatabaseService());
      await provider.loadFor('user-a');
      await provider.add(bsa);
      await provider.add(royalEnfield); // terbaru di atas

      expect(provider.favorites.first.title, 'Royal Enfield');

      provider.toggleSort();
      expect(provider.favorites.first.title, 'BSA Gold Star');

      provider.toggleSort();
      expect(provider.favorites.first.title, 'Royal Enfield');
    });

    test('removeAll hanya mengosongkan favorit akun yang login', () async {
      final db = FakeDatabaseService();
      final provider = FavoritesProvider(db);

      await provider.loadFor('user-b');
      await provider.add(royalEnfield);
      provider.clear();

      await provider.loadFor('user-a');
      await provider.add(royalEnfield);
      await provider.removeAll();

      expect(provider.favorites, isEmpty);
      expect(db.rows['user-a'], isEmpty);
      expect(db.rows['user-b']!.length, 1);
    });
  });

  group('ThemeProvider', () {
    test('default terang jika belum ada pengaturan', () async {
      final provider = ThemeProvider(FakePreferencesService());
      await provider.load();
      expect(provider.mode, ThemeMode.light);
    });

    test(
      'setMode menyimpan "dark" dan terbaca lagi setelah aplikasi dibuka ulang',
      () async {
        final prefs = FakePreferencesService();
        await ThemeProvider(prefs).setMode(ThemeMode.dark);
        expect(prefs.savedTheme, 'dark');

        // Simulasi aplikasi ditutup lalu dibuka: provider baru, prefs sama.
        final reopened = ThemeProvider(prefs);
        await reopened.load();
        expect(reopened.mode, ThemeMode.dark);
      },
    );
  });

  group('MotorcycleProvider', () {
    final sampleJson = File('test/fixtures/search_sample.json')
        .readAsStringSync();

    test('kategori mengubah query yang dikirim ke API', () async {
      final queries = <String>[];
      final provider = MotorcycleProvider(
        WikipediaService(
          client: MockClient((request) async {
            queries.add(request.url.queryParameters['q']!);
            return http.Response(sampleJson, 200);
          }),
        ),
      );

      await provider.load();
      provider.selectCategory(MotorcycleProvider.categories[1]); // INGGRIS
      await Future<void>.delayed(Duration.zero);

      expect(queries.first, MotorcycleProvider.categories[0].query);
      expect(queries.last, MotorcycleProvider.categories[1].query);
      expect(queries.last, contains('BSA_motorcycles'));
      expect(provider.status, LoadStatus.success);
    });

    test('query ASIA memakai kategori per tahun 1955–1979', () {
      final asia = MotorcycleProvider.categories.last.query;
      expect(asia, contains('Motorcycles_introduced_in_1955'));
      expect(asia, contains('Motorcycles_introduced_in_1979'));
      expect(asia, isNot(contains('Motorcycles_introduced_in_1980')));
    });

    test('pencarian dibatasi ke kategori motor era klasik', () {
      final provider = MotorcycleProvider(
        WikipediaService(
          client: MockClient((_) async => http.Response(sampleJson, 200)),
        ),
      );

      provider.onSearchChanged('norton');
      expect(provider.effectiveQuery, startsWith('norton incategory:'));
      expect(
        provider.effectiveQuery,
        contains('Motorcycles_introduced_in_the_1950s'),
      );

      provider.onSearchChanged('   ');
      expect(provider.effectiveQuery, MotorcycleProvider.categories[0].query);
      provider.dispose(); // batalkan timer debounce
    });

    test('debounce: hanya 1 request walau mengetik 3 kali cepat', () async {
      var calls = 0;
      final provider = MotorcycleProvider(
        WikipediaService(
          client: MockClient((_) async {
            calls++;
            return http.Response(sampleJson, 200);
          }),
        ),
      );

      provider.onSearchChanged('n');
      provider.onSearchChanged('no');
      provider.onSearchChanged('norton');
      await Future<void>.delayed(const Duration(milliseconds: 700));

      expect(calls, 1);
    });

    test(
      'kembali ke kategori lama memakai cache, refresh tetap request',
      () async {
        var calls = 0;
        final provider = MotorcycleProvider(
          WikipediaService(
            client: MockClient((_) async {
              calls++;
              return http.Response(sampleJson, 200);
            }),
          ),
        );

        await provider.load(); // SEMUA
        provider.selectCategory(MotorcycleProvider.categories[1]); // INGGRIS
        await Future<void>.delayed(Duration.zero);
        provider.selectCategory(MotorcycleProvider.categories[0]); // SEMUA lagi
        await Future<void>.delayed(Duration.zero);
        expect(calls, 2);
        expect(provider.status, LoadStatus.success);

        await provider.refresh();
        expect(calls, 3);
      },
    );

    test('pencarian satu huruf tidak mengirim request', () async {
      var calls = 0;
      final provider = MotorcycleProvider(
        WikipediaService(
          client: MockClient((_) async {
            calls++;
            return http.Response(sampleJson, 200);
          }),
        ),
      );

      provider.onSearchChanged('t');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(calls, 0);

      provider.onSearchChanged('tr');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(calls, 1);
    });

    test('hasil kosong → status empty', () async {
      final provider = MotorcycleProvider(
        WikipediaService(
          client: MockClient((_) async => http.Response('{"pages":[]}', 200)),
        ),
      );

      await provider.load();
      expect(provider.status, LoadStatus.empty);
    });
  });
}

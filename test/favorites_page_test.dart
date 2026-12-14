import 'package:flutter_test/flutter_test.dart';
import 'package:klasikmotor_3011/models/motorcycle.dart';
import 'package:klasikmotor_3011/pages/favorites_page.dart';
import 'package:klasikmotor_3011/providers/favorites_provider.dart';
import 'package:klasikmotor_3011/services/database_service.dart';
import 'package:klasikmotor_3011/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Database palsu di memori, agar test tidak memakai SQLite asli.
class _MemoryDatabase implements DatabaseService {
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

const _bsa = Motorcycle(
  pageId: 1,
  key: 'BSA_Gold_Star',
  title: 'BSA Gold Star',
  excerpt: '',
  description: 'Motorcycle made by BSA from 1938 to 1963',
);

const _vincent = Motorcycle(
  pageId: 2,
  key: 'Vincent_Black_Shadow',
  title: 'Vincent Black Shadow',
  excerpt: '',
);

void main() {
  Future<FavoritesProvider> pumpPage(
    WidgetTester tester,
    List<Motorcycle> saved,
  ) async {
    final provider = FavoritesProvider(_MemoryDatabase());
    await provider.loadFor('user-a');
    for (final motorcycle in saved) {
      await provider.add(motorcycle);
    }

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(theme: AppTheme.light, home: const FavoritesPage()),
      ),
    );
    return provider;
  }

  testWidgets('tanpa favorit menampilkan pesan kosong', (tester) async {
    await pumpPage(tester, []);

    expect(find.text('Arsip kosong.'), findsOneWidget);
    expect(find.text('0 MOTOR TERSIMPAN · GESER KIRI UNTUK HAPUS'), findsOne);
    expect(find.byTooltip('Hapus semua favorit'), findsNothing);
  });

  testWidgets('menampilkan motor yang disimpan', (tester) async {
    await pumpPage(tester, [_bsa, _vincent]);

    expect(find.text('BSA Gold Star'), findsOneWidget);
    expect(find.text('Vincent Black Shadow'), findsOneWidget);
    expect(find.text('2 MOTOR TERSIMPAN · GESER KIRI UNTUK HAPUS'), findsOne);
  });

  testWidgets('hapus semua → konfirmasi → daftar kosong', (tester) async {
    final provider = await pumpPage(tester, [_bsa, _vincent]);

    await tester.tap(find.byTooltip('Hapus semua favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus semua favorit?'), findsOneWidget);

    await tester.tap(find.text('HAPUS SEMUA'));
    await tester.pumpAndSettle();

    expect(provider.favorites, isEmpty);
    expect(find.text('Arsip kosong.'), findsOneWidget);
  });

  testWidgets('BATAL pada konfirmasi tidak menghapus apa pun', (tester) async {
    final provider = await pumpPage(tester, [_bsa]);

    await tester.tap(find.byTooltip('Hapus semua favorit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();

    expect(provider.favorites.length, 1);
  });
}

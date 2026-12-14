import 'package:flutter_test/flutter_test.dart';
import 'package:klasikmotor_3011/pages/login_page.dart';
import 'package:klasikmotor_3011/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Widget test: validasi form Login berjalan sebelum menghubungi Firebase,
/// jadi test ini tidak butuh Firebase sama sekali.
void main() {
  testWidgets('MASUK dengan form kosong menampilkan pesan validasi', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const LoginPage()));

    await tester.tap(find.text('MASUK'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });

  testWidgets('tombol mata menampilkan/menyembunyikan password', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const LoginPage()));

    expect(find.byTooltip('Tampilkan password'), findsOneWidget);
    await tester.tap(find.byTooltip('Tampilkan password'));
    await tester.pump();
    expect(find.byTooltip('Sembunyikan password'), findsOneWidget);
  });
}

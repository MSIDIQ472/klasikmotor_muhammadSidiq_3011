import 'package:flutter_test/flutter_test.dart';
import 'package:klasikmotor_3011/pages/register_page.dart';
import 'package:klasikmotor_3011/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Widget test: validasi form Daftar berjalan sebelum menghubungi Firebase,
/// jadi test ini tidak butuh Firebase sama sekali.
void main() {
  Future<void> pumpRegister(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const RegisterPage()),
    );
  }

  Future<void> tapDaftar(WidgetTester tester) async {
    final button = find.text('DAFTAR');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('form kosong menampilkan semua pesan validasi', (tester) async {
    await pumpRegister(tester);
    await tapDaftar(tester);

    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
    expect(find.text('Ulangi password.'), findsOneWidget);
  });

  testWidgets('konfirmasi password yang berbeda ditolak', (tester) async {
    await pumpRegister(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sidiq');
    await tester.enterText(fields.at(1), 'sidiq@contoh.com');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia321');
    await tapDaftar(tester);

    expect(find.text('Konfirmasi password tidak sama.'), findsOneWidget);
    expect(find.text('Nama wajib diisi.'), findsNothing);
  });

  testWidgets('email tidak valid dan password pendek ditolak', (tester) async {
    await pumpRegister(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sidiq');
    await tester.enterText(fields.at(1), 'sidiq-at-contoh');
    await tester.enterText(fields.at(2), '123');
    await tester.enterText(fields.at(3), '123');
    await tapDaftar(tester);

    expect(find.text('Format email tidak valid.'), findsOneWidget);
    expect(find.text('Password minimal 6 karakter.'), findsOneWidget);
  });
}

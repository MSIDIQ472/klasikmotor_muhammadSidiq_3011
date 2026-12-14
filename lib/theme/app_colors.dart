import 'package:material_ui/material_ui.dart';

/// Palet warna KlasikMotor ("Arsip Garasi").
///
/// Semua warna dikumpulkan di satu tempat supaya tidak ada kode hex
/// yang tersebar di halaman. Halaman cukup memanggil AppColors.racingRed, dst.
class AppColors {
  AppColors._(); // private constructor: class ini tidak untuk dibuat objeknya

  // Palet utama (dari brief desain)
  static const Color ivory = Color(0xFFF4F0E6);
  static const Color charcoal = Color(0xFF242522);
  static const Color racingRed = Color(0xFFA43A2C);
  static const Color mutedOlive = Color(0xFF73765D);
  static const Color vintageGrey = Color(0xFFA6A39B);

  // Turunan, ditambahkan di Fase 2:
  // oliveInk dipakai untuk teks kecil karena mutedOlive kontrasnya kurang (±4,1:1).
  static const Color oliveInk = Color(0xFF5C5F48);
  // Latar kotak placeholder gambar.
  static const Color paperShade = Color(0xFFE4DED0);

  // Tema gelap
  static const Color darkSurface = Color(0xFF2E2F2B);
  static const Color redOnDark = Color(0xFFC2543F);
}

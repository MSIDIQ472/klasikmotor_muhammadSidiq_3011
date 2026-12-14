import 'package:material_ui/material_ui.dart';

/// Gaya teks KlasikMotor.
///
/// Fraunces dan IBM Plex Sans adalah *variable font*: satu file berisi semua
/// ketebalan. Agar ketebalan benar-benar berubah, kita isi dua hal:
///   - fontWeight        → dipahami Flutter (semantik, aksesibilitas)
///   - fontVariations    → memberi tahu file font ketebalan yang dipakai
class AppTextStyles {
  AppTextStyles._();

  static const String serif = 'Fraunces';
  static const String sans = 'IBMPlexSans';
  static const String mono = 'IBMPlexMono';

  /// Membuat TextStyle variable font dengan ketebalan [weight] (100–900).
  static TextStyle _variable(
    String family,
    double size,
    int weight, {
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // Judul (serif)
  static final TextStyle display = _variable(serif, 40, 700, height: 1.05);
  static final TextStyle headline = _variable(serif, 30, 700, height: 1.1);
  static final TextStyle title = _variable(serif, 18, 600, height: 1.2);

  // Isi (sans-serif)
  static final TextStyle body = _variable(sans, 15, 400, height: 1.5);
  static final TextStyle bodySmall = _variable(sans, 13, 400, height: 1.45);
  static final TextStyle button = _variable(sans, 14, 600, letterSpacing: 1.4);

  // Label meta kapital (monospace, file statis Medium 500)
  static const TextStyle meta = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.4,
  );

  /// TextTheme untuk ThemeData, supaya widget bawaan Material
  /// (AppBar, TextField, SnackBar, dll.) ikut memakai font kita.
  static TextTheme textTheme(Color textColor) {
    return TextTheme(
      displaySmall: display.copyWith(color: textColor),
      headlineMedium: headline.copyWith(color: textColor),
      titleMedium: title.copyWith(color: textColor),
      bodyLarge: body.copyWith(color: textColor),
      bodyMedium: body.copyWith(color: textColor),
      bodySmall: bodySmall.copyWith(color: textColor),
      labelLarge: button.copyWith(color: textColor),
      labelSmall: meta.copyWith(color: textColor),
    );
  }
}

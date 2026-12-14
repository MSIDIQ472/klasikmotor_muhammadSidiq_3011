/// Sistem spacing berbasis kelipatan 4.
/// Dipakai seperti: SizedBox(height: AppSpacing.lg)
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Jarak kiri-kanan isi layar.
  static const double screen = 20;

  /// Radius sudut: kecil dan tegas, bukan kartu bulat besar.
  static const double radiusSmall = 2;
  static const double radiusImage = 4;

  /// Semua gambar motor memakai rasio 4:3.
  static const double imageAspectRatio = 4 / 3;
}

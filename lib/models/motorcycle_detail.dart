import 'motorcycle.dart';

/// Ringkasan artikel untuk halaman detail, dari endpoint:
/// GET /api/rest_v1/page/summary/{key}
///
/// Field yang dipakai (diverifikasi dari respons asli "Greeves_(motorcycles)"):
/// title, description, extract, timestamp, content_urls.mobile.page.
/// Untuk artikel tanpa gambar, key "thumbnail" dan "originalimage" TIDAK ADA
/// di JSON. Untuk artikel bergambar, dokumentasi Wikimedia menyebut bentuknya
/// {"source": "...", "width": ..., "height": ...}. Kode di bawah dibuat aman
/// untuk kedua kondisi.
class MotorcycleDetail {
  const MotorcycleDetail({
    required this.title,
    required this.extract,
    required this.articleUrl,
    this.description,
    this.imageUrl,
    this.lastUpdated,
  });

  final String title;

  /// Paragraf ringkasan artikel (teks polos, tanpa HTML).
  final String extract;

  /// Link artikel lengkap untuk tombol "Baca artikel lengkap".
  final String articleUrl;
  final String? description;

  /// Gambar terbesar yang tersedia, null jika artikel tidak punya gambar.
  final String? imageUrl;

  /// Waktu artikel terakhir diubah di Wikipedia.
  final DateTime? lastUpdated;

  factory MotorcycleDetail.fromJson(Map<String, dynamic> json) {
    final original = json['originalimage'] as Map<String, dynamic>?;
    final thumbnail = json['thumbnail'] as Map<String, dynamic>?;
    final contentUrls = json['content_urls'] as Map<String, dynamic>?;
    final mobile = contentUrls?['mobile'] as Map<String, dynamic>?;
    final desktop = contentUrls?['desktop'] as Map<String, dynamic>?;
    final title = json['title'] as String;

    return MotorcycleDetail(
      title: title,
      extract: (json['extract'] as String? ?? '').trim(),
      description: emptyToNull(json['description'] as String?),
      imageUrl: _pickImage(original, thumbnail),
      articleUrl:
          (mobile?['page'] ?? desktop?['page']) as String? ??
          'https://en.wikipedia.org/wiki/${Uri.encodeComponent(title.replaceAll(' ', '_'))}',
      lastUpdated: DateTime.tryParse(json['timestamp'] as String? ?? ''),
    );
  }

  /// Gambar asli Wikipedia bisa berukuran ribuan piksel (beberapa MB),
  /// sehingga lama sekali dimuat di HP. Jika gambar asli lebih lebar dari
  /// 960 px, pakai thumbnail yang diperbesar ke 960 px (ukuran standar
  /// Wikimedia). Jika tidak, gambar asli sudah cukup kecil untuk dipakai.
  static String? _pickImage(
    Map<String, dynamic>? original,
    Map<String, dynamic>? thumbnail,
  ) {
    final originalUrl = normalizeImageUrl(original?['source'] as String?);
    final thumbnailUrl = normalizeImageUrl(thumbnail?['source'] as String?);
    final originalWidth = original?['width'] as int? ?? 0;

    if (thumbnailUrl != null && (originalUrl == null || originalWidth > 960)) {
      return thumbnailUrl.replaceFirst(RegExp(r'/\d+px-'), '/960px-');
    }
    return originalUrl ?? thumbnailUrl;
  }
}

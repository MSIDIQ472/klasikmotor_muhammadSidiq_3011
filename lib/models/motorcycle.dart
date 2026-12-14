/// Satu item katalog, dibuat dari hasil endpoint pencarian Wikipedia:
/// GET /w/rest.php/v1/search/page?q=...&limit=...
///
/// Contoh satu item JSON (asli, 10 Des 2026):
/// {
///   "id": 18187125,
///   "key": "Royal_Enfield",
///   "title": "Royal Enfield",
///   "excerpt": "... <span class=\"searchmatch\">motorcycles</span> ...",
///   "matched_title": null,
///   "anchor": null,
///   "description": "Indian motorcycle manufacturing company",
///   "thumbnail": { "mimetype": "image/jpeg", "width": 60, "height": 45,
///                  "duration": null, "url": "//thumb.wikimedia.org/...60px-..." }
/// }
class Motorcycle {
  const Motorcycle({
    required this.pageId,
    required this.key,
    required this.title,
    required this.excerpt,
    this.description,
    this.thumbnailUrl,
  });

  final int pageId;

  /// ID unik artikel di Wikipedia, mis. "Royal_Enfield_Classic".
  /// Dipakai untuk endpoint detail, tag Hero, dan primary key SQLite.
  final String key;
  final String title;

  /// Potongan teks hasil pencarian, sudah bersih dari tag HTML.
  final String excerpt;

  /// Deskripsi singkat. Null jika API mengirim null atau string kosong.
  final String? description;

  /// URL gambar lengkap (https://...). Null jika artikel tidak punya gambar.
  final String? thumbnailUrl;

  /// Deskripsi Wikipedia yang terlalu umum, tidak menambah informasi
  /// di kartu karena semua isi katalog memang motor.
  static const Set<String> _genericDescriptions = {
    'type of motorcycle',
    'motorcycle',
    'motorcycle model',
    'type of motor scooter',
  };

  /// Deskripsi untuk ditampilkan di kartu. Null jika kosong atau terlalu
  /// umum (mis. "Type of motorcycle").
  String? get displayDescription {
    final text = description;
    if (text == null) return null;
    return _genericDescriptions.contains(text.toLowerCase()) ? null : text;
  }

  /// Membuat Motorcycle dari satu item JSON hasil pencarian.
  factory Motorcycle.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'] as Map<String, dynamic>?;
    return Motorcycle(
      pageId: json['id'] as int,
      key: json['key'] as String,
      title: json['title'] as String,
      excerpt: cleanHtml(json['excerpt'] as String? ?? ''),
      description: emptyToNull(json['description'] as String?),
      thumbnailUrl: normalizeImageUrl(thumbnail?['url'] as String?),
    );
  }

  /// Membaca baris dari tabel SQLite `favorites`.
  factory Motorcycle.fromMap(Map<String, Object?> map) {
    return Motorcycle(
      pageId: map['page_id'] as int,
      key: map['page_key'] as String,
      title: map['title'] as String,
      excerpt: map['excerpt'] as String? ?? '',
      description: map['description'] as String?,
      thumbnailUrl: map['thumbnail_url'] as String?,
    );
  }

  /// Mengubah objek menjadi Map untuk disimpan ke SQLite.
  /// user_uid dan created_at diisi oleh DatabaseService.
  Map<String, Object?> toMap() {
    return {
      'page_id': pageId,
      'page_key': key,
      'title': title,
      'excerpt': excerpt,
      'description': description,
      'thumbnail_url': thumbnailUrl,
    };
  }

  /// URL gambar dengan lebar lain. Thumbnail dari pencarian hanya 60 px,
  /// terlalu kecil untuk kartu. Wikimedia menaruh lebar di nama file:
  /// ".../60px-Nama.jpg" → ".../330px-Nama.jpg".
  /// Pakai lebar standar Wikimedia saja (mis. 250, 330, 500, 960);
  /// lebar lain seperti 640 ditolak server dengan kode 400.
  /// Jika gambar hasil ubahan gagal dimuat, errorBuilder di UI menampilkan
  /// placeholder, jadi aplikasi tetap aman.
  String? thumbnailUrlWithWidth(int width) {
    final url = thumbnailUrl;
    if (url == null) return null;
    return url.replaceFirst(RegExp(r'/\d+px-'), '/${width}px-');
  }

  @override
  bool operator ==(Object other) => other is Motorcycle && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// Mengubah URL protokol-relatif "//host/..." menjadi "https://host/...".
/// Image.network tidak bisa memuat URL yang diawali "//".
String? normalizeImageUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('//')) return 'https:$url';
  return url;
}

/// API kadang mengirim "" (string kosong) untuk description.
/// Kita samakan dengan null agar UI cukup mengecek null.
String? emptyToNull(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  return value.trim();
}

/// Menghapus tag HTML (mis. <span class="searchmatch">) dan
/// mengubah entitas HTML umum (&quot; &amp; ...) menjadi karakter biasa.
String cleanHtml(String html) {
  final withoutTags = html.replaceAll(RegExp(r'<[^>]*>'), '');
  return withoutTags
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(
        '&amp;',
        '&',
      ) // terakhir, agar "&amp;quot;" tidak salah diubah
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

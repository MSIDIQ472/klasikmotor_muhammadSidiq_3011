import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/motorcycle.dart';
import '../models/motorcycle_detail.dart';

/// Error dari WikipediaService. [message] sudah berbahasa Indonesia
/// dan siap ditampilkan ke pengguna.
class WikipediaException implements Exception {
  const WikipediaException(this.message);

  final String message;

  @override
  String toString() => 'WikipediaException: $message';
}

/// Semua komunikasi HTTP ke Wikipedia ada di sini (W4).
/// Widget TIDAK boleh memanggil http langsung; widget → provider → service.
class WikipediaService {
  /// [client] bisa diganti dengan MockClient saat testing, sehingga test
  /// tidak memakai jaringan asli (W8).
  /// [timeout] bisa diperkecil saat testing agar test timeout tidak lama.
  /// [retryDelay] jeda sebelum mencoba ulang saat server membalas 429.
  WikipediaService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
    this.retryDelay = const Duration(seconds: 2),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;
  final Duration retryDelay;

  static const String _host = 'en.wikipedia.org';

  /// Wikimedia meminta User-Agent yang menjelaskan siapa pemanggilnya.
  static const Map<String, String> _headers = {
    'User-Agent': 'KlasikMotor/1.0 (tugas Aplikasi Mobile Universitas Andalas)',
    'Accept': 'application/json',
  };

  /// Mencari artikel. Contoh URL yang dibuat:
  /// https://en.wikipedia.org/w/rest.php/v1/search/page?q=classic+motorcycles&limit=30
  ///
  /// Artikel tanpa foto dibuang karena katalog ini butuh gambar motornya.
  /// Supaya daftar tidak terlalu pendek, diminta 2x [limit] lalu dipotong.
  Future<List<Motorcycle>> searchMotorcycles(
    String query, {
    int limit = 15,
  }) async {
    final uri = Uri.https(_host, '/w/rest.php/v1/search/page', {
      'q': query,
      'limit': '${limit * 2}',
    });
    final json = await _getJson(uri);

    final pages = json['pages'];
    if (pages is! List) {
      throw const WikipediaException('Format data dari server tidak sesuai.');
    }

    return pages
        .whereType<Map<String, dynamic>>()
        .map(Motorcycle.fromJson)
        // Halaman "List of ..." adalah daftar, bukan artikel satu motor.
        .where((motorcycle) => !motorcycle.key.startsWith('List_of'))
        .where((motorcycle) => motorcycle.thumbnailUrl != null)
        .take(limit)
        .toList();
  }

  /// Mengambil ringkasan satu artikel berdasarkan key hasil pencarian.
  /// Contoh: https://en.wikipedia.org/api/rest_v1/page/summary/Greeves_(motorcycles)
  Future<MotorcycleDetail> fetchSummary(String key) async {
    // pathSegments meng-encode karakter khusus di key (mis. "/") dengan benar.
    final uri = Uri(
      scheme: 'https',
      host: _host,
      pathSegments: ['api', 'rest_v1', 'page', 'summary', key],
    );
    final json = await _getJson(uri);
    return MotorcycleDetail.fromJson(json);
  }

  /// GET + timeout + cek statusCode + decode JSON, dipakai kedua method di atas.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    http.Response response;
    try {
      response = await _client.get(uri, headers: _headers).timeout(timeout);
      // 429 dari Wikipedia biasanya hanya sebentar. Tunggu lalu coba sekali
      // lagi sebelum menampilkan error ke pengguna.
      if (response.statusCode == 429) {
        await Future<void>.delayed(retryDelay);
        response = await _client.get(uri, headers: _headers).timeout(timeout);
      }
    } on TimeoutException {
      throw const WikipediaException(
        'Server terlalu lama merespons. Coba lagi.',
      );
    } on SocketException {
      throw const WikipediaException('Tidak ada koneksi internet.');
    } on http.ClientException {
      throw const WikipediaException('Tidak dapat terhubung ke Wikipedia.');
    }

    switch (response.statusCode) {
      case 200:
        break;
      case 404:
        throw const WikipediaException('Artikel tidak ditemukan.');
      case 429:
        throw const WikipediaException(
          'Terlalu banyak permintaan ke Wikipedia. Tunggu sebentar lalu coba lagi.',
        );
      default:
        throw WikipediaException(
          'Gagal memuat data (kode ${response.statusCode}).',
        );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException();
    } on FormatException {
      throw const WikipediaException('Format data dari server tidak sesuai.');
    }
  }
}

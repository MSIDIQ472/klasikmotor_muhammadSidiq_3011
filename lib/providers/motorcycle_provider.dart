import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/motorcycle.dart';
import '../models/motorcycle_detail.dart';
import '../services/wikipedia_service.dart';

/// Status pemuatan katalog. UI memilih tampilan berdasarkan nilai ini.
enum LoadStatus { initial, loading, success, empty, error }

/// Satu chip kategori. Setiap kategori = query berbeda ke API,
/// jadi filternya jujur berasal dari Wikipedia, bukan data buatan.
class MotorcycleCategory {
  const MotorcycleCategory(this.id, this.label, this.query);

  final String id;
  final String label;
  final String query;
}

/// State katalog: daftar motor, kategori, pencarian, dan cache detail.
/// Dipakai HomePage (daftar) dan MotorcycleDetailPage (ringkasan artikel).
class MotorcycleProvider extends ChangeNotifier {
  MotorcycleProvider(this._service);

  final WikipediaService _service;

  // Query memakai filter kategori Wikipedia (incategory:), bukan teks bebas.
  // Pencarian teks bebas seperti "classic motorcycles" ikut memunculkan
  // artikel balap (MotoGP), majalah, museum, dan motor modern.
  //
  // Dua incategory dalam satu query = harus memenuhi keduanya, jadi
  // "merek X" DAN "diluncurkan di era klasik". Hasilnya model motor
  // (bergambar motor), bukan artikel perusahaan (bergambar logo).
  static const String _classicEra =
      'Motorcycles_introduced_in_the_1920s|Motorcycles_introduced_in_the_1930s|'
      'Motorcycles_introduced_in_the_1940s|Motorcycles_introduced_in_the_1950s|'
      'Motorcycles_introduced_in_the_1960s|Motorcycles_introduced_in_the_1970s';

  // Motor Jepang di Wikipedia memakai kategori per tahun, bukan per dekade.
  static final String _japaneseEra = [
    for (var year = 1955; year <= 1979; year++)
      'Motorcycles_introduced_in_$year',
  ].join('|');

  static final List<MotorcycleCategory> categories = [
    MotorcycleCategory(
      'all',
      'SEMUA',
      'incategory:Motorcycles_introduced_in_the_1930s|Motorcycles_introduced_in_the_1940s|'
          'Motorcycles_introduced_in_the_1950s|Motorcycles_introduced_in_the_1960s',
    ),
    MotorcycleCategory(
      'uk',
      'INGGRIS',
      'incategory:BSA_motorcycles|Triumph_motorcycles|Norton_motorcycles|'
          'Royal_Enfield_motorcycles|Vincent_motorcycles|Matchless_motorcycles|'
          'AJS_motorcycles|Ariel_motorcycles|Velocette_motorcycles '
          'incategory:$_classicEra',
    ),
    MotorcycleCategory(
      'us',
      'AMERIKA',
      'incategory:Harley-Davidson_motorcycles|Indian_motorcycles '
          'incategory:$_classicEra',
    ),
    MotorcycleCategory(
      'eu',
      'EROPA',
      'incategory:BMW_motorcycles|Ducati_motorcycles|Moto_Guzzi_motorcycles|'
          'NSU_motorcycles|Zündapp_motorcycles|DKW_motorcycles|'
          'MV_Agusta_motorcycles|Benelli_motorcycles|Gilera_motorcycles|'
          'Laverda_motorcycles '
          'incategory:$_classicEra',
    ),
    MotorcycleCategory(
      'asia',
      'ASIA',
      'incategory:Honda_motorcycles|Yamaha_motorcycles|Suzuki_motorcycles|'
          'Kawasaki_motorcycles '
          'incategory:$_japaneseEra',
    ),
  ];

  List<Motorcycle> _items = [];
  LoadStatus _status = LoadStatus.initial;
  String _errorMessage = '';
  MotorcycleCategory _category = categories.first;
  String _searchText = '';

  Timer? _debounce;
  int _requestId = 0; // mencegah hasil request lama menimpa yang baru
  final Map<String, MotorcycleDetail> _detailCache = {};
  final Map<String, List<Motorcycle>> _resultCache = {};

  List<Motorcycle> get items => List.unmodifiable(_items);
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  MotorcycleCategory get category => _category;
  String get searchText => _searchText;

  /// Query yang benar-benar dikirim ke API.
  /// Jika pengguna mengetik sesuatu, pencarian dibatasi ke motor yang
  /// diluncurkan tahun 1920-an sampai 1970-an, agar yang muncul tetap
  /// motor klasik (mis. "triumph" → Triumph Tiger 100, bukan Triumph modern).
  String get effectiveQuery {
    final text = _searchText.trim();
    if (text.isEmpty) return _category.query;
    return '$text incategory:$_classicEra';
  }

  /// Memuat katalog. Dipanggil saat halaman dibuka, saat kategori atau
  /// kata kunci berubah, dan saat tombol "Coba lagi" ditekan.
  ///
  /// Hasil setiap query disimpan di [_resultCache], jadi kembali ke kategori
  /// yang sudah pernah dibuka tidak perlu request ulang ke Wikipedia.
  Future<void> load({bool useCache = true}) async {
    final requestId = ++_requestId;
    final query = effectiveQuery;

    final cached = useCache ? _resultCache[query] : null;
    if (cached != null) {
      _items = cached;
      _status = cached.isEmpty ? LoadStatus.empty : LoadStatus.success;
      notifyListeners();
      return;
    }

    _status = LoadStatus.loading;
    notifyListeners();

    try {
      final result = await _service.searchMotorcycles(query);
      if (requestId != _requestId) return; // sudah ada request yang lebih baru
      _resultCache[query] = result;
      _items = result;
      _status = result.isEmpty ? LoadStatus.empty : LoadStatus.success;
    } on WikipediaException catch (e) {
      if (requestId != _requestId) return;
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Pull-to-refresh: selalu ambil data terbaru, abaikan cache.
  Future<void> refresh() => load(useCache: false);

  void selectCategory(MotorcycleCategory category) {
    if (category.id == _category.id) return;
    _category = category;
    _searchText = '';
    load();
  }

  /// Dipanggil setiap kali teks pencarian berubah. Request baru dikirim
  /// 500 ms setelah pengguna berhenti mengetik (debounce).
  ///
  /// Satu huruf saja (mis. "t") belum dikirim: hasilnya tidak berguna dan
  /// hanya menambah request ke Wikipedia. Kotak kosong tetap memuat ulang
  /// katalog kategori aktif.
  void onSearchChanged(String text) {
    _searchText = text;
    _debounce?.cancel();
    if (text.trim().length == 1) return;
    _debounce = Timer(const Duration(milliseconds: 500), load);
  }

  /// Mengambil ringkasan artikel, dengan cache agar tidak request berulang.
  Future<MotorcycleDetail> fetchDetail(String key) async {
    final cached = _detailCache[key];
    if (cached != null) return cached;
    final detail = await _service.fetchSummary(key);
    _detailCache[key] = detail;
    return detail;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

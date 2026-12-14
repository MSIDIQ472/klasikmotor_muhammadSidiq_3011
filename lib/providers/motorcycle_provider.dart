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

  static const List<MotorcycleCategory> categories = [
    MotorcycleCategory('all', 'SEMUA', 'classic motorcycles'),
    MotorcycleCategory('uk', 'INGGRIS', 'British motorcycle manufacturer'),
    MotorcycleCategory('us', 'AMERIKA', 'American motorcycle manufacturer'),
    MotorcycleCategory('eu', 'EROPA', 'Italian German motorcycle manufacturer'),
    MotorcycleCategory('asia', 'ASIA', 'Japanese motorcycle manufacturer'),
  ];

  List<Motorcycle> _items = [];
  LoadStatus _status = LoadStatus.initial;
  String _errorMessage = '';
  MotorcycleCategory _category = categories.first;
  String _searchText = '';

  Timer? _debounce;
  int _requestId = 0; // mencegah hasil request lama menimpa yang baru
  final Map<String, MotorcycleDetail> _detailCache = {};

  List<Motorcycle> get items => List.unmodifiable(_items);
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  MotorcycleCategory get category => _category;
  String get searchText => _searchText;

  /// Query yang benar-benar dikirim ke API.
  /// Jika pengguna mengetik sesuatu, kata "motorcycle" ditambahkan bila belum
  /// ada, agar hasil tetap relevan (mis. "triumph" → "triumph motorcycle").
  String get effectiveQuery {
    final text = _searchText.trim();
    if (text.isEmpty) return _category.query;
    return text.toLowerCase().contains('motor') ? text : '$text motorcycle';
  }

  /// Memuat (atau memuat ulang) katalog. Dipanggil saat halaman dibuka,
  /// saat pull-to-refresh, dan saat tombol "Coba lagi" ditekan.
  Future<void> load() async {
    final requestId = ++_requestId;
    _status = LoadStatus.loading;
    notifyListeners();

    try {
      final result = await _service.searchMotorcycles(effectiveQuery);
      if (requestId != _requestId) return; // sudah ada request yang lebih baru
      _items = result;
      _status = result.isEmpty ? LoadStatus.empty : LoadStatus.success;
    } on WikipediaException catch (e) {
      if (requestId != _requestId) return;
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void selectCategory(MotorcycleCategory category) {
    if (category.id == _category.id) return;
    _category = category;
    _searchText = '';
    load();
  }

  /// Dipanggil setiap kali teks pencarian berubah. Request baru dikirim
  /// 500 ms setelah pengguna berhenti mengetik (debounce).
  void onSearchChanged(String text) {
    _searchText = text;
    _debounce?.cancel();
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

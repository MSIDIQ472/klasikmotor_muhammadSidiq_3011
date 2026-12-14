import 'package:flutter/foundation.dart';

import '../models/motorcycle.dart';
import '../services/database_service.dart';

/// State favorit (W3), disimpan permanen di SQLite (W5).
/// Dipakai di tiga halaman: Katalog (ikon hati di kartu), Detail (tombol
/// favorit), dan Favorit (daftar + swipe-to-delete).
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._db);

  final DatabaseService _db;

  String? _uid;
  List<Motorcycle> _favorites = [];

  /// false: terbaru di atas (urutan simpan). true: urut abjad A–Z.
  bool _sortByTitle = false;
  bool get sortByTitle => _sortByTitle;

  List<Motorcycle> get favorites {
    if (!_sortByTitle) return List.unmodifiable(_favorites);
    final sorted = [..._favorites]
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return List.unmodifiable(sorted);
  }

  void toggleSort() {
    _sortByTitle = !_sortByTitle;
    notifyListeners();
  }

  bool get isEmpty => _favorites.isEmpty;

  bool isFavorite(String key) => _favorites.any((m) => m.key == key);

  /// Memuat favorit milik pengguna yang sedang login.
  Future<void> loadFor(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    _favorites = await _db.getFavorites(uid);
    notifyListeners();
  }

  /// Dipanggil saat logout agar favorit akun lain tidak terlihat.
  void clear() {
    _uid = null;
    _favorites = [];
    notifyListeners();
  }

  /// Menambah jika belum favorit, menghapus jika sudah.
  Future<void> toggle(Motorcycle motorcycle) async {
    if (isFavorite(motorcycle.key)) {
      await remove(motorcycle.key);
    } else {
      await add(motorcycle);
    }
  }

  Future<void> add(Motorcycle motorcycle) async {
    final uid = _uid;
    if (uid == null) return;
    // Ubah tampilan dulu agar terasa cepat, lalu simpan ke database.
    _favorites = [motorcycle, ..._favorites];
    notifyListeners();
    await _db.addFavorite(uid, motorcycle);
  }

  /// Mengosongkan seluruh favorit akun yang sedang login.
  Future<void> removeAll() async {
    final uid = _uid;
    if (uid == null || _favorites.isEmpty) return;
    _favorites = [];
    notifyListeners();
    await _db.removeAllFavorites(uid);
  }

  Future<void> remove(String key) async {
    final uid = _uid;
    if (uid == null) return;
    _favorites = _favorites.where((m) => m.key != key).toList();
    notifyListeners();
    await _db.removeFavorite(uid, key);
  }
}

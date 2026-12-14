import 'package:material_ui/material_ui.dart';

import '../services/preferences_service.dart';

/// Pengaturan tema terang/gelap/sistem (W5: shared_preferences).
/// Dipakai MaterialApp (membaca) dan ProfilePage (mengubah).
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._prefs);

  final PreferencesService _prefs;

  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;

  /// Membaca tema tersimpan. Dipanggil sekali saat aplikasi mulai.
  Future<void> load() async {
    final saved = await _prefs.getThemeMode();
    _mode = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.light,
    );
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _prefs.setThemeMode(mode.name); // "light" | "dark" | "system"
  }
}

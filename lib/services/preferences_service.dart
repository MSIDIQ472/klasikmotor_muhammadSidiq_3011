import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan ringan yang disimpan dengan shared_preferences (W5).
///
/// Key yang dipakai:
///   theme_mode  →  "light" | "dark" | "system"
///
/// Password TIDAK PERNAH disimpan di sini; sesi login diurus Firebase.
class PreferencesService {
  PreferencesService({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const String keyThemeMode = 'theme_mode';

  Future<String?> getThemeMode() => _prefs.getString(keyThemeMode);

  Future<void> setThemeMode(String value) =>
      _prefs.setString(keyThemeMode, value);
}

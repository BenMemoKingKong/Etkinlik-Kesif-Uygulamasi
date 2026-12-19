import 'package:material_ui/material_ui.dart';

import '../services/settings_storage.dart';

/// Açık / koyu tema tercihini tutar ve kalıcı olarak saklar.
class ThemeProvider extends ChangeNotifier {
  final SettingsStorage _storage;

  ThemeProvider(this._storage);

  ThemeMode _mode = ThemeMode.system; // Varsayılan: telefonun ayarı neyse o.
  ThemeMode get mode => _mode;

  Future<void> load() async {
    final saved = await _storage.loadThemeMode();
    _mode = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
    notifyListeners();
  }

  /// Ekranda o an hangi tema görünüyorsa tersine çevirir.
  Future<void> toggle(Brightness current) async {
    _mode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _storage.saveThemeMode(_mode.name);
  }
}

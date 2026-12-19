import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';

/// Favorileri cihazda kalıcı olarak saklar.
///
/// shared_preferences, telefonda (web'de tarayıcının localStorage'ında)
/// küçük anahtar-değer verilerini tutar; uygulama kapanınca silinmez.
///
/// Sadece id değil, etkinliğin tamamını saklıyoruz. Böylece favoriler ekranı
/// API çökse bile (ya da internet yokken) dolu görünür.
class FavoritesStorage {
  static const _key = 'favorite_events';

  Future<List<Event>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Event.fromJson)
          .toList();
    } catch (_) {
      // Kayıt bozulmuşsa uygulamayı çökertmek yerine boş liste ile başla.
      return [];
    }
  }

  Future<void> save(List<Event> events) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(events.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}

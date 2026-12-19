import 'package:flutter/foundation.dart';

import '../models/event.dart';
import '../services/favorites_storage.dart';

/// Favori etkinlikleri yönetir ve her değişiklikte cihaza kaydeder.
class FavoritesProvider extends ChangeNotifier {
  final FavoritesStorage _storage;

  FavoritesProvider(this._storage);

  /// id -> Event. Map kullanınca "bu favori mi?" sorusu listeyi baştan sona
  /// gezmeden, anında cevaplanır.
  final Map<String, Event> _favorites = {};

  List<Event> get favorites {
    final list = _favorites.values.toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  bool isFavorite(String id) => _favorites.containsKey(id);

  Future<void> load() async {
    final saved = await _storage.load();
    _favorites
      ..clear()
      ..addEntries(saved.map((e) => MapEntry(e.id, e)));
    notifyListeners();
  }

  Future<void> toggle(Event event) async {
    if (_favorites.containsKey(event.id)) {
      _favorites.remove(event.id);
    } else {
      _favorites[event.id] = event;
    }
    // Önce ekranı güncelle (kullanıcı beklemesin), sonra kaydet.
    notifyListeners();
    await _storage.save(_favorites.values.toList());
  }
}

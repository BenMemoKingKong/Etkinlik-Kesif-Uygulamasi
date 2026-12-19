import 'package:etkinlik_kesif/models/event.dart';
import 'package:etkinlik_kesif/providers/favorites_provider.dart';
import 'package:etkinlik_kesif/services/favorites_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('favoriler kaydedilir ve yeniden açılınca geri gelir', () async {
    SharedPreferences.setMockInitialValues({});
    final event = Event.fromJson({
      'id': 'evt-001',
      'title': 'Test',
      'startDate': '2026-10-21T18:00:00+03:00',
    });

    final first = FavoritesProvider(FavoritesStorage());
    await first.load();
    await first.toggle(event);
    expect(first.isFavorite('evt-001'), isTrue);

    // "Uygulamayı kapatıp açmak": yeni bir provider aynı depodan okur.
    final second = FavoritesProvider(FavoritesStorage());
    await second.load();
    expect(second.isFavorite('evt-001'), isTrue);
    expect(second.favorites.single.title, 'Test');
  });
}

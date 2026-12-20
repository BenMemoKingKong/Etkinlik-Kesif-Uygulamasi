import 'package:etkinlik_kesif/event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('API JSON\'u Event nesnesine çevrilir', () {
    final event = Event.fromJson({
      'id': 'evt-001',
      'title': 'Flutter Workshop',
      'category': 'Workshop',
      'location': 'Davutpaşa',
      'imageUrl': 'https://picsum.photos/800/450',
      'startDate': '2026-10-21T18:00:00+03:00',
      'endDate': '2026-10-21T20:00:00+03:00',
      'capacity': 60,
      'registeredCount': 42,
      'isOnline': false,
      'tags': ['flutter'],
    });

    expect(event.title, 'Flutter Workshop');
    expect(event.capacity - event.registeredCount, 18);
    expect(event.tags, ['flutter']);
    // Listede açıklama gelmez, boş metin olmalı (çökmemeli).
    expect(event.description, '');
    // Saat telefonun/bilgisayarın yerel saatine çevrilmeli (UTC kalmamalı).
    expect(event.startDate.isUtc, false);
    expect(event.endDate.isUtc, false);
  });
}

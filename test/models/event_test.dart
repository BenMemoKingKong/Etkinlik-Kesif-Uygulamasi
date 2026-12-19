import 'package:etkinlik_kesif/models/event.dart';
import 'package:etkinlik_kesif/models/event_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sample = {
    'id': 'evt-001',
    'title': 'Flutter ile İlk Uygulamanı Yayınla',
    'category': 'Workshop',
    'startDate': '2026-10-21T18:00:00+03:00',
    'endDate': '2026-10-21T20:00:00+03:00',
    'location': 'Davutpaşa Kampüsü',
    'organizer': 'MOBILAB',
    'imageUrl': 'https://picsum.photos/seed/evt001/800/450',
    'capacity': 60,
    'registeredCount': 42,
    'isOnline': false,
    'tags': ['flutter', 'mobil'],
  };

  test('API JSON\'u Event nesnesine doğru çevrilir', () {
    final event = Event.fromJson(sample);
    expect(event.id, 'evt-001');
    expect(event.category, 'Workshop');
    expect(event.remainingSeats, 18);
    expect(event.tags, ['flutter', 'mobil']);
    expect(event.description, isNull);
    expect(event.startDate.toUtc(), DateTime.utc(2026, 10, 21, 15));
  });

  test('eksik alanlar uygulamayı çökertmez', () {
    final event = Event.fromJson({'id': 'x'});
    expect(event.title, 'İsimsiz etkinlik');
    expect(event.tags, isEmpty);
    expect(event.remainingSeats, 0);
  });

  test('toJson -> fromJson aynı etkinliği verir (favori kaydı için)', () {
    final event = Event.fromJson({...sample, 'description': 'Açıklama'});
    final copy = Event.fromJson(event.toJson());
    expect(copy.title, event.title);
    expect(copy.startDate, event.startDate);
    expect(copy.description, 'Açıklama');
  });

  test('sayfa cevabı okunur', () {
    final page = EventPage.fromJson({
      'items': [sample],
      'page': 1,
      'limit': 10,
      'total': 25,
      'hasMore': true,
    });
    expect(page.items, hasLength(1));
    expect(page.hasMore, isTrue);
    expect(page.total, 25);
  });
}

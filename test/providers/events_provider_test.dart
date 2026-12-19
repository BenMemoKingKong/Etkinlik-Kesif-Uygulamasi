import 'dart:convert';

import 'package:etkinlik_kesif/providers/events_provider.dart';
import 'package:etkinlik_kesif/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _event(String id) => {
  'id': id,
  'title': 'Etkinlik $id',
  'category': 'Workshop',
  'startDate': '2026-10-21T18:00:00+03:00',
};

void main() {
  test('ilk sayfa ve sonraki sayfa yüklenir', () async {
    final api = ApiService(
      client: MockClient((request) async {
        final page = int.parse(request.url.queryParameters['page'] ?? '1');
        return http.Response(
          jsonEncode({
            'items': [_event('e$page')],
            'page': page,
            'hasMore': page < 2,
          }),
          200,
        );
      }),
    );
    final provider = EventsProvider(api);

    await provider.refresh();
    expect(provider.events.map((e) => e.id), ['e1']);
    expect(provider.hasMore, isTrue);

    await provider.loadMore();
    expect(provider.events.map((e) => e.id), ['e1', 'e2']);
    expect(provider.hasMore, isFalse);
  });

  test('hata olursa error dolar, liste boşalır', () async {
    final api = ApiService(
      client: MockClient((request) async => http.Response('x', 500)),
    );
    final provider = EventsProvider(api);
    await provider.refresh();
    expect(provider.error, isNotNull);
    expect(provider.isLoading, isFalse);
    expect(provider.events, isEmpty);
  });
}

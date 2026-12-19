import 'dart:convert';

import 'package:etkinlik_kesif/services/api_exception.dart';
import 'package:etkinlik_kesif/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('filtreler sorgu parametresi olarak gönderilir', () async {
    late Uri requested;
    final api = ApiService(
      client: MockClient((request) async {
        requested = request.url;
        return _json({'items': [], 'page': 2, 'total': 0, 'hasMore': false});
      }),
    );
    await api.fetchEvents(page: 2, query: ' flutter ', category: 'Workshop');
    expect(requested.path, '/events');
    expect(requested.queryParameters['q'], 'flutter');
    expect(requested.queryParameters['category'], 'Workshop');
    expect(requested.queryParameters['page'], '2');
  });

  test('boş arama parametresi gönderilmez', () async {
    late Uri requested;
    final api = ApiService(
      client: MockClient((request) async {
        requested = request.url;
        return _json({'items': []});
      }),
    );
    await api.fetchEvents(query: '   ');
    expect(requested.queryParameters.containsKey('q'), isFalse);
  });

  test('500 hatasında tekrar dener ve sonunda başarılı olur', () async {
    var calls = 0;
    final api = ApiService(
      client: MockClient((request) async {
        calls++;
        if (calls < 3) return http.Response('error', 500);
        return _json({
          'items': ['Panel', 'Workshop'],
        });
      }),
    );
    expect(await api.fetchCategories(), ['Panel', 'Workshop']);
    expect(calls, 3);
  });

  test('sürekli 500 dönerse anlaşılır bir ApiException fırlatır', () async {
    final api = ApiService(
      client: MockClient((request) async => http.Response('error', 503)),
    );
    expect(api.fetchCategories(), throwsA(isA<ApiException>()));
  });

  test('404 tekrar denenmez', () async {
    var calls = 0;
    final api = ApiService(
      client: MockClient((request) async {
        calls++;
        return http.Response('not found', 404);
      }),
    );
    await expectLater(
      api.fetchEventDetail('yok'),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404),
      ),
    );
    expect(calls, 1);
  });
}

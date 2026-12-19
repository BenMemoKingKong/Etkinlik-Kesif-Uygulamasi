import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/event.dart';
import '../models/event_page.dart';
import 'api_exception.dart';

/// API ile konuşan tek sınıf. Ekranlar HTTP'yi bilmez, sadece bu sınıfı çağırır.
///
/// `http.Client` dışarıdan verilebiliyor: testlerde gerçek internete çıkmadan
/// sahte (mock) bir client verip hata/yavaşlık senaryolarını deneyebiliyoruz.
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Etkinlik listesini (bir sayfasını) getirir.
  /// Boş bırakılan filtreler isteğe hiç eklenmez.
  Future<EventPage> fetchEvents({
    int page = 1,
    int limit = ApiConfig.pageSize,
    String? query,
    String? category,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'limit': '$limit',
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (category != null && category.isNotEmpty) 'category': category,
    };
    final json = await _getJson('/events', params);
    return EventPage.fromJson(json as Map<String, dynamic>);
  }

  /// Tek bir etkinliğin açıklama dahil tüm detayını getirir.
  Future<Event> fetchEventDetail(String id) async {
    final json = await _getJson('/events/${Uri.encodeComponent(id)}');
    return Event.fromJson(json as Map<String, dynamic>);
  }

  /// Kategori adlarının listesini getirir.
  Future<List<String>> fetchCategories() async {
    final json = await _getJson('/categories');
    final items = (json as Map<String, dynamic>)['items'] as List<dynamic>?;
    return (items ?? const []).map((e) => e.toString()).toList();
  }

  /// Bütün isteklerin geçtiği ortak fonksiyon: zaman aşımı, tekrar deneme
  /// ve hata çevirisi tek yerde yapılır.
  Future<dynamic> _getJson(String path, [Map<String, String>? params]) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: params);

    ApiException? lastError;
    for (var attempt = 0; attempt <= ApiConfig.maxRetries; attempt++) {
      if (attempt > 0) {
        // Her denemede biraz daha uzun bekle (0.5 sn, 1 sn...).
        // Sunucu zaten zorlanıyorsa üst üste yüklenmemiş oluruz.
        await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
      }
      try {
        final response = await _client.get(uri).timeout(ApiConfig.timeout);

        if (response.statusCode == 200) {
          // utf8.decode: Türkçe karakterler (ş, ğ, ı) bozulmasın diye.
          return jsonDecode(utf8.decode(response.bodyBytes));
        }
        lastError = _errorForStatus(response.statusCode);
        // 4xx hataları (ör. 404 bulunamadı) tekrar denemekle düzelmez.
        if (response.statusCode < 500) throw lastError;
      } on ApiException {
        rethrow;
      } on TimeoutException {
        lastError = const ApiException(
          'Sunucu çok geç yanıt verdi. Lütfen tekrar dene.',
        );
      } on FormatException {
        lastError = const ApiException(
          'Sunucudan beklenmedik bir yanıt geldi.',
        );
      } catch (_) {
        // İnternet yok, DNS hatası vb.
        lastError = const ApiException(
          'Sunucuya bağlanılamadı. İnternet bağlantını kontrol et.',
        );
      }
    }
    throw lastError!;
  }

  ApiException _errorForStatus(int code) {
    if (code == 404) {
      return ApiException('Aradığın etkinlik bulunamadı.', statusCode: code);
    }
    if (code >= 500) {
      return ApiException(
        'Sunucuda geçici bir sorun var. Tekrar dene.',
        statusCode: code,
      );
    }
    return ApiException('İstek işlenemedi (kod $code).', statusCode: code);
  }
}

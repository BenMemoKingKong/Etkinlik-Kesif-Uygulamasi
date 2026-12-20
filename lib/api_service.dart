import 'dart:convert';
import 'package:http/http.dart' as http;
import 'event.dart';

class ApiService {
static const String baseUrl = 'https://mobilab-task-api.vercel.app';

Future<List<Event>> fetchEvents({int page = 1, String query = '', String? category}) async{
  final params = {'page': '$page', 'limit': '10'};
  if (query.isNotEmpty) {
    params['q'] = query;
  }
  if (category != null) {
    params['category'] = category;
  }
  final url = Uri.parse('$baseUrl/events').replace(queryParameters: params);

  final response = await http
        .get(url)
        .timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Sunucu hatası: ${response.statusCode}');
  }
  final Map<String,dynamic> body = jsonDecode(response.body);
  final List<dynamic> items = body['items'];

  return items.map((item) => Event.fromJson(item)).toList();

}

// Listede açıklama gelmiyor, onu tek etkinliğin detayından alıyoruz.
Future<Event> fetchEventDetail(String id) async{
  final url = Uri.parse('$baseUrl/events/$id');

  final response = await http
        .get(url)
        .timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Sunucu hatası: ${response.statusCode}');
  }
  return Event.fromJson(jsonDecode(response.body));
}
}

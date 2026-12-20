import 'dart:convert';
import 'package:http/http.dart' as http;
import 'event.dart';

class ApiService {
static const String baseUrl = 'https://mobilab-task-api.vercel.app';
Future<List<Event>> fetchEvents({int page = 1}) async{
  final url = Uri.parse('$baseUrl/events?page=$page&limit=10');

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
}

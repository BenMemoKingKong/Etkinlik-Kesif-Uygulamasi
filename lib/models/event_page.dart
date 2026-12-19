import 'event.dart';

/// `/events` uç noktasının cevabı tek bir sayfadır:
/// etkinlikler + sayfalama bilgisi (`page`, `total`, `hasMore`).
class EventPage {
  final List<Event> items;
  final int page;
  final int total;
  final bool hasMore;

  const EventPage({
    required this.items,
    required this.page,
    required this.total,
    required this.hasMore,
  });

  factory EventPage.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Event.fromJson)
        .toList();
    return EventPage(
      items: items,
      page: (json['page'] as num?)?.toInt() ?? 1,
      total: (json['total'] as num?)?.toInt() ?? items.length,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }
}

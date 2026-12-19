/// API'den gelen bir etkinliği temsil eden model sınıfı.
///
/// API bize JSON (metin) gönderir. Bu sınıf o metni Dart'ın anlayacağı,
/// alanları belli bir nesneye çevirir. Böylece kodun geri kalanında
/// `event['title']` gibi hataya açık yazımlar yerine `event.title` kullanırız.
class Event {
  final String id;
  final String title;
  final String category;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final String organizer;
  final String imageUrl;
  final int capacity;
  final int registeredCount;
  final bool isOnline;
  final List<String> tags;

  /// Liste uç noktası açıklamayı göndermez, sadece detay uç noktası gönderir.
  /// Bu yüzden `?` ile "boş olabilir" (nullable) yaptık.
  final String? description;

  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.organizer,
    required this.imageUrl,
    required this.capacity,
    required this.registeredCount,
    required this.isOnline,
    required this.tags,
    this.description,
  });

  /// Kalan kontenjan. Negatif çıkmasın diye 0'ın altına düşürmüyoruz.
  int get remainingSeats {
    final remaining = capacity - registeredCount;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isFull => remainingSeats == 0;

  /// JSON haritasından (Map) Event üretir.
  /// API'den bir alan eksik ya da beklenmedik tipte gelirse uygulama
  /// çökmesin diye her alana makul bir varsayılan değer veriyoruz.
  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? 'İsimsiz etkinlik',
      category: json['category'] as String? ?? 'Diğer',
      startDate: _parseDate(json['startDate']),
      endDate: _parseDate(json['endDate'] ?? json['startDate']),
      location: json['location'] as String? ?? '',
      organizer: json['organizer'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      registeredCount: (json['registeredCount'] as num?)?.toInt() ?? 0,
      isOnline: json['isOnline'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((tag) => tag.toString())
          .toList(),
      description: json['description'] as String?,
    );
  }

  /// Event'i tekrar JSON'a çevirir. Favorileri telefona kaydederken kullanıyoruz.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'location': location,
    'organizer': organizer,
    'imageUrl': imageUrl,
    'capacity': capacity,
    'registeredCount': registeredCount,
    'isOnline': isOnline,
    'tags': tags,
    if (description != null) 'description': description,
  };

  static DateTime _parseDate(dynamic value) {
    // tryParse hatalı metinde çökmek yerine null döner.
    // "+03:00" gibi saat dilimi bilgisini anlayıp UTC'ye çevirir,
    // biz de ekranda göstermeden önce toLocal() ile yerel saate döneriz.
    return DateTime.tryParse(value?.toString() ?? '')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }
}

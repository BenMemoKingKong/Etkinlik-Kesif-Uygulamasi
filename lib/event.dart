class Event {


    final String id;
    final String title;
    final String category;
    final String location;
    final String imageUrl;
    final DateTime startDate;
    final DateTime endDate;
    final String organizer;
    final int capacity;
    final int registeredCount;
    final bool isOnline;
    final List<String> tags;
    final String description;

    const Event({


        required this.id,
        required this.title,
        required this.category,
        required this.location,
        required this.imageUrl,
        required this.startDate,
        required this.endDate,
        required this.organizer,
        required this.capacity,
        required this.registeredCount,
        required this.isOnline,
        required this.tags,
        required this.description,

    });


    factory Event.fromJson(Map<String, dynamic> json){
        return Event(

        id: json['id'],
        title: json['title'],
        category: json['category'],
        location: json['location'],
        imageUrl: json['imageUrl'],
        startDate: DateTime.parse(json['startDate']).toLocal(),
        endDate: DateTime.parse(json['endDate']).toLocal(),
        organizer: json['organizer'] ?? '',
        capacity: json['capacity'] ?? 0,
        registeredCount: json['registeredCount'] ?? 0,
        isOnline: json['isOnline'] ?? false,
        tags: List<String>.from(json['tags'] ?? []),
        description: json['description'] ?? '',



        );
    }




}
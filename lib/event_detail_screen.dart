import 'package:material_ui/material_ui.dart';
import 'api_service.dart';
import 'event.dart';
import 'favorites.dart';


class EventDetailScreen extends StatelessWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  String _formatDate(DateTime d) {
    final gun = d.day.toString().padLeft(2, '0');
    final ay = d.month.toString().padLeft(2, '0');
    final saat = d.hour.toString().padLeft(2, '0');
    final dakika = d.minute.toString().padLeft(2, '0');
    return '$gun.$ay.${d.year} $saat:$dakika';
  }

  @override
  Widget build(BuildContext context) {
    final kalan = event.capacity - event.registeredCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        actions: [FavoriteButton(eventId: event.id)],
      ),
      body: ListView(
        children: [
          // Listedeki resimle aynı tag: geçişte resim büyüyerek buraya gelir.
          Hero(
            tag: 'resim-${event.id}',
            child: Image.network(
              event.imageUrl,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 220,
                color: Colors.grey.shade300,
                child: const Center(child: Icon(Icons.image_not_supported, size: 48)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Chip(label: Text(event.category)),
                const SizedBox(height: 16),
                _bilgiSatiri(Icons.calendar_today,
                    '${_formatDate(event.startDate)} - ${_formatDate(event.endDate)}'),
                _bilgiSatiri(event.isOnline ? Icons.wifi : Icons.location_on,
                    event.isOnline ? 'Online' : event.location),
                _bilgiSatiri(Icons.person, event.organizer),
                _bilgiSatiri(Icons.people,
                    kalan > 0 ? '$kalan kişilik yer kaldı (${event.capacity} kapasite)' : 'Kontenjan dolu'),
                const SizedBox(height: 16),
                // Açıklama listede gelmediği için detay isteğiyle ayrıca çekiliyor.
                FutureBuilder<Event>(
                  future: ApiService().fetchEventDetail(event.id),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: LinearProgressIndicator(),
                      );
                    }
                    if (snapshot.hasError) {
                      return const Text('Açıklama yüklenemedi.');
                    }
                    final description = snapshot.data!.description;
                    if (description.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Açıklama',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(description),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: event.tags.map((t) => Chip(label: Text('#$t'))).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bilgiSatiri(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/event.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../widgets/event_image.dart';
import '../widgets/favorite_button.dart';
import '../widgets/state_views.dart';

/// Etkinlik detay ekranı.
///
/// Listeden gelen bilgiyi (başlık, tarih, görsel) hemen gösterir;
/// sadece listede olmayan açıklamayı `/events/{id}` ile ayrıca çeker.
/// Böylece kullanıcı boş bir ekran yerine anında içerik görür.
class EventDetailScreen extends StatefulWidget {
  final Event event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Future<Event> _detailFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _detailFuture = context.read<ApiService>().fetchEventDetail(
      widget.event.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            actions: [FavoriteButton(event: event)],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'event-image-${event.id}',
                child: EventImage(url: event.imageUrl),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(
              children: [
                Text(
                  event.category.toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(event.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),
                _DetailTile(
                  icon: Icons.calendar_today_outlined,
                  title: Formatters.longDate(event.startDate),
                  subtitle: Formatters.timeRange(
                    event.startDate,
                    event.endDate,
                  ),
                ),
                _DetailTile(
                  icon: event.isOnline
                      ? Icons.videocam_outlined
                      : Icons.place_outlined,
                  title: event.isOnline ? 'Online etkinlik' : 'Konum',
                  subtitle: event.location,
                ),
                _DetailTile(
                  icon: Icons.groups_outlined,
                  title: 'Düzenleyen',
                  subtitle: event.organizer,
                ),
                _DetailTile(
                  icon: Icons.event_seat_outlined,
                  title: event.isFull
                      ? 'Kontenjan doldu'
                      : '${event.remainingSeats} yer kaldı',
                  subtitle:
                      '${event.registeredCount} / ${event.capacity} kişi kayıtlı',
                ),
                if (event.tags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in event.tags) Chip(label: Text('#$tag')),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                Text('Açıklama', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                // FutureBuilder: Future'ın durumuna göre (bekliyor / hata /
                // veri geldi) farklı widget gösterir.
                FutureBuilder<Event>(
                  future: _detailFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: LoadingView(message: 'Açıklama yükleniyor...'),
                      );
                    }
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return ErrorView(
                        message: error is ApiException
                            ? error.message
                            : 'Açıklama yüklenemedi.',
                        onRetry: () => setState(_load),
                      );
                    }
                    final description = snapshot.data?.description;
                    return Text(
                      (description == null || description.isEmpty)
                          ? 'Bu etkinlik için açıklama eklenmemiş.'
                          : description,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _DetailTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}

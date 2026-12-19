import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/event.dart';
import '../screens/event_detail_screen.dart';
import 'event_image.dart';
import 'favorite_button.dart';

/// Listede tek bir etkinliği gösteren kart. Dokununca detay ekranı açılır.
class EventCard extends StatelessWidget {
  final Event event;
  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EventDetailScreen(event: event),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              // Hero: aynı tag'e sahip görsel, detay ekranına "uçarak" geçer.
              // Kullanıcı hangi karta dokunduğunu gözüyle takip eder.
              child: Hero(
                tag: 'event-image-${event.id}',
                child: EventImage(url: event.imageUrl),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _Badge(text: event.category),
                            if (event.isOnline) const _Badge(text: 'Online'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          event.title,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          icon: Icons.schedule,
                          text: Formatters.shortDateTime(event.startDate),
                        ),
                        const SizedBox(height: 2),
                        _InfoRow(
                          icon: event.isOnline
                              ? Icons.videocam_outlined
                              : Icons.place_outlined,
                          text: event.location,
                        ),
                      ],
                    ),
                  ),
                  FavoriteButton(event: event),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

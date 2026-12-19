import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/state_views.dart';

/// Favoriye eklenen etkinlikler. Veriler cihazdan okunur, internet gerekmez.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().favorites;
    if (favorites.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_border,
        title: 'Henüz favorin yok',
        message: 'Beğendiğin etkinliklerdeki kalbe dokun, burada görünsün.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => EventCard(event: favorites[index]),
    );
  }
}

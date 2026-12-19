import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/event.dart';
import '../providers/favorites_provider.dart';

/// Kalp butonu. Favori durumu değişince küçük bir "zıplama" animasyonu yapar;
/// kullanıcı dokunuşunun işe yaradığını görsün diye.
class FavoriteButton extends StatelessWidget {
  final Event event;
  const FavoriteButton({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    // context.watch: favoriler değişince bu buton yeniden çizilir.
    final isFav = context.watch<FavoritesProvider>().isFavorite(event.id);
    return IconButton(
      tooltip: isFav ? 'Favorilerden çıkar' : 'Favorilere ekle',
      onPressed: () => context.read<FavoritesProvider>().toggle(event),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isFav),
          color: isFav ? Colors.redAccent : null,
        ),
      ),
    );
  }
}

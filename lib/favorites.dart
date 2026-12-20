import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Favorites {
  static const _key = 'favorite_ids';
  static final ValueNotifier<Set<String>> ids = ValueNotifier({});

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    ids.value = (prefs.getStringList(_key) ?? []).toSet();
  }

  static Future<void> toggle(String id) async {
    final yeni = Set<String>.from(ids.value);
    if (yeni.contains(id)) {
      yeni.remove(id);
    } else {
      yeni.add(id);
    }
    ids.value = yeni;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, yeni.toList());
  }
}

class FavoriteButton extends StatelessWidget {
  final String eventId;

  const FavoriteButton({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: Favorites.ids,
      builder: (context, ids, _) {
        final favoriMi = ids.contains(eventId);
        return IconButton(
          icon: Icon(
            favoriMi ? Icons.favorite : Icons.favorite_border,
            color: favoriMi ? Colors.red : null,
          ),
          onPressed: () => Favorites.toggle(eventId),
        );
      },
    );
  }
}
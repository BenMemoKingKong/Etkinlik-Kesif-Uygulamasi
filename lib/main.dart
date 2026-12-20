import 'package:material_ui/material_ui.dart';

import 'event_list_screen.dart';
import 'favorites.dart';


// Uygulamanın teması. ValueNotifier değişince onu dinleyen widget yeniden çizilir
// (favorilerdeki yöntemin aynısı).
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Favorites.load();
  runApp(const EtkinlikApp());
}

class EtkinlikApp extends StatelessWidget {
  const EtkinlikApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema değişince MaterialApp yeniden çizilsin diye themeMode'u dinliyoruz.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Etkinlik Keşif',
          home: const EventListScreen(),
          theme: ThemeData(colorSchemeSeed: Colors.indigo),
          // Koyu tema: aynı renk, sadece parlaklık koyu.
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.dark,
          ),
          themeMode: mode,
          // Tema anında değişsin. Geçiş animasyonu açıkken liste kartları
          // ilk karedeki (eski) renklerde kalıyordu.
          themeAnimationDuration: Duration.zero,
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'event_list_screen.dart';
import 'favorites.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Favorites.load();
  runApp(const EtkinlikApp());
}

class EtkinlikApp extends StatelessWidget {
  const EtkinlikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Etkinlik Keşif',
      home: const EventListScreen(),
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
    );
  }
}

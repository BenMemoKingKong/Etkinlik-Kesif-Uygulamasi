import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import 'events_screen.dart';
import 'favorites_screen.dart';

/// Alt menülü ana iskelet: "Keşfet" ve "Favoriler" sekmeleri.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'Etkinlik Keşfet' : 'Favorilerim'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Açık temaya geç' : 'Koyu temaya geç',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => context.read<ThemeProvider>().toggle(
              Theme.of(context).brightness,
            ),
          ),
        ],
      ),
      // IndexedStack iki sekmeyi de bellekte tutar: sekme değiştirip geri
      // dönünce liste kaldığın yerden devam eder, baştan yüklenmez.
      body: IndexedStack(
        index: _index,
        children: const [EventsScreen(), FavoritesScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Keşfet',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoriler',
          ),
        ],
      ),
    );
  }
}

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/events_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/favorites_storage.dart';
import 'services/settings_storage.dart';

Future<void> main() async {
  // runApp'ten önce async iş yapacaksak Flutter'ı önceden hazırlamalıyız.
  WidgetsFlutterBinding.ensureInitialized();
  // Tarihlerde "Ekim", "Çarşamba" gibi Türkçe adlar için.
  await initializeDateFormatting('tr_TR');

  final api = ApiService();
  final favorites = FavoritesProvider(FavoritesStorage());
  final theme = ThemeProvider(SettingsStorage());
  // Favorileri ve temayı ilk ekran çizilmeden yükle ki ekran "zıplamasın".
  await Future.wait([favorites.load(), theme.load()]);

  runApp(
    // MultiProvider: bu nesneleri uygulamanın her yerinden erişilebilir yapar.
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: theme),
        // ..init(): provider oluşturulur oluşturulmaz ilk veriyi çekmeye başla.
        ChangeNotifierProvider(create: (_) => EventsProvider(api)..init()),
      ],
      child: const EtkinlikApp(),
    ),
  );
}

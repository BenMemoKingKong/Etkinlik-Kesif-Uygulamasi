import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/events_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/state_views.dart';

/// Arama kutusu, kategori filtresi ve etkinlik listesi.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Kullanıcı listenin sonuna 300 piksel kala bir sonraki sayfayı iste.
    _scrollController.addListener(() {
      final position = _scrollController.position;
      if (position.pixels >= position.maxScrollExtent - 300) {
        context.read<EventsProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    // Controller'lar bellek tutar, ekran kapanınca serbest bırakılmalı.
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<EventsProvider>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventsProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: provider.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Etkinlik veya etiket ara (ör. flutter)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: provider.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Aramayı temizle',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        provider.setQuery('');
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        _CategoryBar(provider: provider),
        // AnimatedSwitcher: yükleniyor -> liste -> hata geçişleri sert
        // değil, yumuşak bir solma ile olur.
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildBody(provider),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(EventsProvider provider) {
    if (provider.isLoading) {
      return const LoadingView(key: ValueKey('loading'));
    }
    if (provider.error != null) {
      return ErrorView(
        key: const ValueKey('error'),
        message: provider.error!,
        onRetry: provider.refresh,
      );
    }
    if (provider.events.isEmpty) {
      return EmptyView(
        key: const ValueKey('empty'),
        icon: Icons.search_off_rounded,
        title: 'Etkinlik bulunamadı',
        message: provider.hasActiveFilter
            ? 'Aramanı veya kategori seçimini değiştirmeyi dene.'
            : 'Şu an listelenecek etkinlik yok.',
        action: provider.hasActiveFilter
            ? OutlinedButton(
                onPressed: _clearFilters,
                child: const Text('Filtreleri temizle'),
              )
            : null,
      );
    }

    final events = provider.events;
    return RefreshIndicator(
      key: const ValueKey('list'),
      onRefresh: provider.refresh, // Aşağı çekerek yenileme
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        // +1: en altta "daha fazla yükleniyor / hata / bitti" satırı.
        itemCount: events.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == events.length) return _ListFooter(provider: provider);
          return EventCard(event: events[index]);
        },
      ),
    );
  }
}

/// Yatay kaydırılan kategori çipleri.
class _CategoryBar extends StatelessWidget {
  final EventsProvider provider;
  const _CategoryBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.categoriesFailed) {
      return TextButton.icon(
        onPressed: provider.loadCategories,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Kategoriler yüklenemedi, tekrar dene'),
      );
    }
    if (provider.categories.isEmpty) return const SizedBox(height: 8);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip(
            'Tümü',
            provider.category == null,
            () => provider.setCategory(null),
          ),
          for (final c in provider.categories)
            _chip(c, provider.category == c, () => provider.setCategory(c)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

/// Listenin en altındaki satır: sonraki sayfa durumu.
class _ListFooter extends StatelessWidget {
  final EventsProvider provider;
  const _ListFooter({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.loadMoreError != null) {
      return Column(
        children: [
          Text(provider.loadMoreError!, textAlign: TextAlign.center),
          TextButton(
            onPressed: provider.loadMore,
            child: const Text('Daha fazla yükle'),
          ),
        ],
      );
    }
    if (provider.hasMore) {
      // Liste ekranı dolduramayacak kadar kısaysa kaydırma olmaz;
      // bu yüzden elle yükleme butonu da koyuyoruz.
      return Center(
        child: TextButton(
          onPressed: provider.loadMore,
          child: const Text('Daha fazla yükle'),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          'Hepsi bu kadar 🎉',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

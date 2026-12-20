import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'favorites.dart';
import 'api_service.dart';
import 'event.dart';
import 'event_detail_screen.dart';
import 'main.dart';


class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final ApiService _api = ApiService();
  List<Event> _events = [];
  bool _isLoading = true;
  String? _error;
  String _query = '';
  String? _selectedCategory;

  List<String> _categories = [];
  Timer? _debounce;

  // Sayfalama: kaçıncı sayfadayız, daha sayfa var mı, şu an yükleniyor mu.
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // Her yeni arama/filtre bir numara alır. Geç gelen eski cevabı böyle tanıyoruz.
  int _requestNo = 0;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  // Her harfte istek atmamak için: kullanıcı 400 ms yazmayı bırakınca ara.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _query = value;
      _loadEvents();
    });
  }

  void _selectCategory(String? category) {
    _selectedCategory = category;
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final no = ++_requestNo;
    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _error = null;
    });
    try {
      final events = await _api.fetchEvents(
        query: _query,
        category: _selectedCategory,
      );
      // Bu arada yeni bir istek başladıysa bu cevap eskidir, kullanma.
      if (no != _requestNo) return;
      setState(() {
        _events = events;
        // Yeni arama/filtre her zaman 1. sayfadan başlar.
        _page = 1;
        // 10 tane geldiyse büyük ihtimalle devamı var; daha azsa liste bitti.
        _hasMore = events.length == 10;
        // Kategorileri ilk (filtresiz) yüklemeden alıyoruz, sonra sabit kalıyor.
        if (_categories.isEmpty) {
          _categories = events.map((e) => e.category).toSet().toList();
        }
        _isLoading = false;
      });
    } catch (e) {
      if (no != _requestNo) return;
      setState(() {
        _error = 'Etkinlikler yüklenemedi.';
        _isLoading = false;
      });
    }
  }

  // "Daha fazla yükle" butonuna basınca bir sonraki sayfayı listenin sonuna ekler.
  Future<void> _loadMore() async {
    final no = _requestNo;
    setState(() => _isLoadingMore = true);
    try {
      final events = await _api.fetchEvents(
        page: _page + 1,
        query: _query,
        category: _selectedCategory,
      );
      if (no != _requestNo) return;
      setState(() {
        _events.addAll(events);
        _page++;
        _hasMore = events.length == 10;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (no != _requestNo) return;
      // Hata olursa liste kaybolmasın; buton yerinde kalır, tekrar basılabilir.
      setState(() => _isLoadingMore = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Daha fazla etkinlik yüklenemedi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Etkinlikler'),
        actions: [
          // Açık/koyu tema düğmesi: themeMode'u tersine çevirir.
          IconButton(
            icon: Icon(themeMode.value == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () {
              setState(() {
                themeMode.value = themeMode.value == ThemeMode.dark
                    ? ThemeMode.light
                    : ThemeMode.dark;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Etkinlik ara...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Tümü'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => _selectCategory(null),
                  ),
                ),
                ..._categories.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _selectedCategory == c,
                      onSelected: (_) => _selectCategory(c),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadEvents,
              child: const Text('Tekrar dene'),
            ),
          ],
        ),
      );
    }
    final events = _events;
    if (events.isEmpty) {
      return const Center(child: Text('Aramana uygun etkinlik bulunamadı.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      // +1: listenin en altına "Daha fazla yükle" satırı için.
      itemCount: events.length + 1,
      itemBuilder: (context, index) {
        if (index == events.length) {
          return _buildLoadMore();
        }
        final event = events[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventDetailScreen(event: event),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero: aynı tag'li resim detay ekranına "uçarak" geçer.
                Hero(
                  tag: 'resim-${event.id}',
                  child: Image.network(
                    event.imageUrl,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 160,
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(Icons.image_not_supported, size: 40),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Row(
                        children: [
                          Expanded(
                            child: Text(event.title,
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          FavoriteButton(eventId: event.id),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.category,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 16),
                          const SizedBox(width: 4),
                          Expanded(child: Text(event.location)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadMore() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_hasMore) {
      return const SizedBox.shrink();
    }
    return Center(
      child: TextButton(
        onPressed: _loadMore,
        child: const Text('Daha fazla yükle'),
      ),
    );
  }
}

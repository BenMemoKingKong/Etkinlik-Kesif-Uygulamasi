import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/event.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

/// Etkinlik listesinin "durumu" (state) burada tutulur.
///
/// Ekran bu sınıfı dinler: bir şey değişince `notifyListeners()` çağırırız,
/// ekran kendini yeniden çizer. Böylece ekran sadece "ne göstereceğini",
/// bu sınıf ise "verinin nereden ve nasıl geldiğini" bilir.
class EventsProvider extends ChangeNotifier {
  final ApiService _api;

  EventsProvider(this._api);

  // ---- Liste durumu ----
  List<Event> _events = [];
  bool _isLoading = false; // İlk sayfa yükleniyor mu?
  String? _error; // İlk sayfa hatası
  bool _isLoadingMore = false; // Sonraki sayfa yükleniyor mu?
  String? _loadMoreError; // Sonraki sayfa hatası
  bool _hasMore = false;
  int _page = 1;

  // ---- Filtreler ----
  String _query = '';
  String? _category;

  // ---- Kategoriler ----
  List<String> _categories = [];
  bool _categoriesFailed = false;

  Timer? _debounce;

  /// Her yeni aramada artan sayaç. Eski (geç gelen) bir cevabın yeni
  /// sonuçların üzerine yazmasını engeller.
  int _requestId = 0;

  List<Event> get events => List.unmodifiable(_events);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoadingMore => _isLoadingMore;
  String? get loadMoreError => _loadMoreError;
  bool get hasMore => _hasMore;
  String get query => _query;
  String? get category => _category;
  List<String> get categories => List.unmodifiable(_categories);
  bool get categoriesFailed => _categoriesFailed;
  bool get hasActiveFilter => _query.trim().isNotEmpty || _category != null;

  /// Uygulama açılınca bir kez çağrılır.
  Future<void> init() async {
    await Future.wait([loadCategories(), refresh()]);
  }

  Future<void> loadCategories() async {
    _categoriesFailed = false;
    notifyListeners();
    try {
      _categories = await _api.fetchCategories();
    } on ApiException {
      _categoriesFailed = true;
    }
    notifyListeners();
  }

  /// Listeyi baştan (1. sayfadan) yükler. Hata sonrası "Tekrar dene" de bunu çağırır.
  Future<void> refresh() async {
    final requestId = ++_requestId;
    _isLoading = true;
    _error = null;
    _loadMoreError = null;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final page = await _api.fetchEvents(
        page: 1,
        query: _query,
        category: _category,
      );
      if (requestId != _requestId) return; // Bu cevap artık eski.
      _events = page.items;
      _hasMore = page.hasMore;
      _page = 1;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      _error = e.message;
      _events = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Sonsuz kaydırma: listenin sonuna gelince bir sonraki sayfayı ekler.
  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    final requestId = _requestId;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _api.fetchEvents(
        page: _page + 1,
        query: _query,
        category: _category,
      );
      if (requestId != _requestId) return;
      // Aynı etkinlik iki sayfada gelirse listede iki kez görünmesin.
      final knownIds = _events.map((e) => e.id).toSet();
      _events = [
        ..._events,
        ...page.items.where((e) => !knownIds.contains(e.id)),
      ];
      _hasMore = page.hasMore;
      _page = page.page;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      _loadMoreError = e.message;
    }
    _isLoadingMore = false;
    notifyListeners();
  }

  /// Arama metni değişti. Her harfte istek atmamak için 400 ms bekleriz
  /// (debounce): kullanıcı yazmayı bırakınca tek bir istek gider.
  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), refresh);
  }

  /// Kategori seçildi. Aynı kategoriye tekrar dokunulursa filtre kalkar.
  void setCategory(String? value) {
    _category = (value == _category) ? null : value;
    _debounce?.cancel();
    refresh();
  }

  void clearFilters() {
    _query = '';
    _category = null;
    _debounce?.cancel();
    refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../data/models/place_model.dart';
import '../../../data/repositories/places_repository.dart';

enum PlaceFilter { all, favorites, recent }

enum ViewState { idle, loading, loaded, error }

class HomeViewModel extends ChangeNotifier {
  final PlacesRepository _repository;

  HomeViewModel({PlacesRepository? repository})
      : _repository = repository ?? PlacesRepository();

  // --- State ---
  ViewState _viewState = ViewState.idle;
  String _errorMessage = '';
  List<Place> _allPlaces = [];
  final List<String> _recentIds = [];
  PlaceFilter _activeFilter = PlaceFilter.all;
  String _searchQuery = '';
  Timer? _debounceTimer;

  // --- Getters ---
  ViewState get viewState => _viewState;
  String get errorMessage => _errorMessage;
  PlaceFilter get activeFilter => _activeFilter;
  String get searchQuery => _searchQuery;
  List<Place> get allPlaces => List.unmodifiable(_allPlaces);
  List<Place> get favoritePlaces =>
      _allPlaces.where((p) => p.isFavorite).toList();

  List<Place> get visiblePlaces {
    List<Place> base;

    switch (_activeFilter) {
      case PlaceFilter.favorites:
        base = _allPlaces.where((p) => p.isFavorite).toList();
        break;
      case PlaceFilter.recent:
        base = _recentIds
            .map((id) => _allPlaces.where((p) => p.id == id).firstOrNull)
            .whereType<Place>()
            .toList();
        break;
      case PlaceFilter.all:
        base = List.from(_allPlaces);
        break;
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      base = base
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.country.toLowerCase().contains(q))
          .toList();
    }

    return base;
  }

  // --- Methods ---
  Future<void> loadPlaces() async {
    _viewState = ViewState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final places = await _repository.getPlaces();
      // Restore isFavorite state across refreshes
      _allPlaces = places.map((p) {
        final existing = _allPlaces.where((e) => e.id == p.id).firstOrNull;
        return existing != null ? p.copyWith(isFavorite: existing.isFavorite) : p;
      }).toList();
      _viewState = ViewState.loaded;
    } catch (e) {
      _errorMessage = 'Unable to load places. Please check your connection.';
      _viewState = ViewState.error;
    }

    notifyListeners();
  }

  Future<void> refresh() => loadPlaces();

  void toggleFavorite(String id) {
    final index = _allPlaces.indexWhere((p) => p.id == id);
    if (index == -1) return;
    _allPlaces[index] =
        _allPlaces[index].copyWith(isFavorite: !_allPlaces[index].isFavorite);
    notifyListeners();
  }

  void markRecent(String id) {
    _recentIds.remove(id);
    _recentIds.insert(0, id);
    if (_recentIds.length > 20) _recentIds.removeLast();
  }

  void setFilter(PlaceFilter filter) {
    if (_activeFilter == filter) return;
    _activeFilter = filter;
    notifyListeners();
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _searchQuery = query.trim();
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _searchQuery = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

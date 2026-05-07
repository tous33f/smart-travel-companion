import 'package:flutter/foundation.dart';
import '../../../data/models/place_model.dart';

enum SortBy { recommended, nameAz, nameZa }

class SearchViewModel extends ChangeNotifier {
  SearchViewModel({
    required List<Place> allPlaces,
    required void Function(String id) onFavoriteTap,
  })  : _allPlaces = List<Place>.from(allPlaces),
        _onFavoriteTap = onFavoriteTap;

  final List<Place> _allPlaces;
  final void Function(String id) _onFavoriteTap;

  // Live search query
  String _query = '';

  // Draft filter state (shown in UI before "Apply Filters" is tapped)
  SortBy _draftSortBy = SortBy.recommended;
  bool _draftFavoritesOnly = false;
  String _draftRegion = '';

  // Applied filter state (drives the results list)
  SortBy _appliedSortBy = SortBy.recommended;
  bool _appliedFavoritesOnly = false;
  String _appliedRegion = '';

  // ── Getters ──────────────────────────────────────────────────────────────

  String get query => _query;
  SortBy get draftSortBy => _draftSortBy;
  bool get draftFavoritesOnly => _draftFavoritesOnly;
  String get draftRegion => _draftRegion;

  bool get hasActiveFilters =>
      _appliedSortBy != SortBy.recommended ||
      _appliedFavoritesOnly ||
      _appliedRegion.isNotEmpty;

  List<String> get regions {
    final unique = <String>{};
    for (final p in _allPlaces) {
      if (p.country.isNotEmpty) unique.add(p.country);
    }
    return unique.toList()..sort();
  }

  List<Place> get filteredPlaces {
    var list = List<Place>.from(_allPlaces);

    // Live query filter
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.country.toLowerCase().contains(q))
          .toList();
    }

    // Applied: Show filter
    if (_appliedFavoritesOnly) {
      list = list.where((p) => p.isFavorite).toList();
    }

    // Applied: Region filter
    if (_appliedRegion.isNotEmpty) {
      list = list.where((p) => p.country == _appliedRegion).toList();
    }

    // Applied: Sort
    switch (_appliedSortBy) {
      case SortBy.nameAz:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortBy.nameZa:
        list.sort((a, b) => b.name.compareTo(a.name));
      case SortBy.recommended:
        break;
    }

    return list;
  }

  // ── Mutators ─────────────────────────────────────────────────────────────

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  void setDraftSortBy(SortBy sortBy) {
    _draftSortBy = sortBy;
    notifyListeners();
  }

  void setDraftFavoritesOnly(bool value) {
    _draftFavoritesOnly = value;
    notifyListeners();
  }

  void setDraftRegion(String region) {
    _draftRegion = region;
    notifyListeners();
  }

  void applyFilters() {
    _appliedSortBy = _draftSortBy;
    _appliedFavoritesOnly = _draftFavoritesOnly;
    _appliedRegion = _draftRegion;
    notifyListeners();
  }

  void clearAll() {
    _query = '';
    _draftSortBy = SortBy.recommended;
    _draftFavoritesOnly = false;
    _draftRegion = '';
    _appliedSortBy = SortBy.recommended;
    _appliedFavoritesOnly = false;
    _appliedRegion = '';
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _allPlaces.indexWhere((p) => p.id == id);
    if (index == -1) return;
    _allPlaces[index] =
        _allPlaces[index].copyWith(isFavorite: !_allPlaces[index].isFavorite);
    _onFavoriteTap(id);
    notifyListeners();
  }
}

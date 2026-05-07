import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_color_scheme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/place_model.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/filter_chips_widget.dart';
import '../widgets/place_card_widget.dart';
import '../widgets/shimmer_card_widget.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/app_drawer.dart';
import '../../detail/views/place_detail_screen.dart';
import '../../detail/viewmodels/place_detail_viewmodel.dart';
import '../../search/views/search_screen.dart';
import '../../search/viewmodels/search_viewmodel.dart';
import '../../favorites/views/favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<Place> _renderedPlaces = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().loadPlaces();
    });
  }

  void _syncAnimatedList(List<Place> newPlaces) {
    final listState = _listKey.currentState;
    if (listState == null) {
      _renderedPlaces = List.from(newPlaces);
      return;
    }

    // Remove items no longer visible
    for (int i = _renderedPlaces.length - 1; i >= 0; i--) {
      if (!newPlaces.any((p) => p.id == _renderedPlaces[i].id)) {
        final removed = _renderedPlaces.removeAt(i);
        listState.removeItem(
          i,
          (context, animation) => SizeTransition(
            sizeFactor: animation,
            child: FadeTransition(
              opacity: animation,
              child: PlaceCardWidget(
                place: removed,
                onFavoriteTap: () {},
                onTap: () {},
              ),
            ),
          ),
          duration: const Duration(milliseconds: 300),
        );
      }
    }

    // Insert new items
    for (int i = 0; i < newPlaces.length; i++) {
      if (!_renderedPlaces.any((p) => p.id == newPlaces[i].id)) {
        _renderedPlaces.insert(i, newPlaces[i]);
        listState.insertItem(i, duration: const Duration(milliseconds: 350));
      }
    }

    // Update existing items (in-place mutation so AnimatedList reflects changes)
    for (int i = 0; i < _renderedPlaces.length; i++) {
      final updated = newPlaces.firstWhere(
        (p) => p.id == _renderedPlaces[i].id,
        orElse: () => _renderedPlaces[i],
      );
      _renderedPlaces[i] = updated;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      drawer: const AppDrawer(),
      appBar: _buildAppBar(context),
      body: Consumer<HomeViewModel>(
        builder: (context, vm, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search + Filter icon
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: HomeSearchBar(
                  onChanged: vm.onSearchChanged,
                  onFilterTap: () => _showFilterSheet(context, vm),
                  onTap: () => _openSearchScreen(context, vm),
                ),
              ),
              // Filter chips
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: FilterChipsRow(
                  activeFilter: vm.activeFilter,
                  onFilterSelected: (filter) {
                    if (filter == PlaceFilter.favorites) {
                      _openFavorites(context);
                    } else {
                      vm.setFilter(filter);
                    }
                  },
                ),
              ),
              // Content area
              Expanded(child: _buildBody(vm)),
            ],
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final colors = context.colors;
    return AppBar(
      backgroundColor: colors.background,
      toolbarHeight: 60,
      leadingWidth: 56,
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: Icon(Icons.menu_rounded, color: colors.textPrimary),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: Text(
        'Explore Places',
        style: AppTextStyles.headlineLarge.copyWith(color: colors.textPrimary),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.notifications_none_rounded,
              color: colors.textPrimary, size: 26),
          onPressed: () {},
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  Widget _buildBody(HomeViewModel vm) {
    switch (vm.viewState) {
      case ViewState.loading:
      case ViewState.idle:
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: PlacesShimmer(),
        );

      case ViewState.error:
        return PlacesEmptyState(
          message: vm.errorMessage,
          onRetry: vm.refresh,
        );

      case ViewState.loaded:
        final places = vm.visiblePlaces;

        if (places.isEmpty) {
          return PlacesEmptyState(
            message: vm.searchQuery.isNotEmpty
                ? 'No places found for "${vm.searchQuery}"'
                : vm.activeFilter == PlaceFilter.favorites
                    ? 'No favorites yet.\nTap the heart on any place!'
                    : 'No recently viewed places.',
          );
        }

        // Sync the AnimatedList with the new places list
        _syncAnimatedList(places);

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: vm.refresh,
          child: AnimatedList(
            key: _listKey,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            initialItemCount: _renderedPlaces.length,
            itemBuilder: (context, index, animation) {
              if (index >= _renderedPlaces.length) return const SizedBox();
              final place = _renderedPlaces[index];
              return _buildAnimatedCard(place, animation, vm);
            },
          ),
        );
    }
  }

  Widget _buildAnimatedCard(
    Place place,
    Animation<double> animation,
    HomeViewModel vm,
  ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: FadeTransition(
        opacity:
            CurvedAnimation(parent: animation, curve: Curves.easeIn),
        child: PlaceCardWidget(
          place: place,
          onFavoriteTap: () => vm.toggleFavorite(place.id),
          onTap: () {
            vm.markRecent(place.id);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => PlaceDetailViewModel(
                    initialIsFavorite: place.isFavorite,
                    onFavoriteTap: () => vm.toggleFavorite(place.id),
                  ),
                  child: PlaceDetailScreen(place: place),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openFavorites(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const FavoritesScreen(),
      ),
    );
  }

  void _openSearchScreen(BuildContext context, HomeViewModel vm) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => SearchViewModel(
            allPlaces: vm.allPlaces,
            onFavoriteTap: vm.toggleFavorite,
          ),
          child: const SearchScreen(),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Builder(
      builder: (context) {
        final colors = context.colors;
        return BottomAppBar(
          color: colors.bottomBarBg,
          elevation: 8,
          shadowColor: colors.shadow,
          surfaceTintColor: Colors.transparent,
          notchMargin: 8,
          shape: const CircularNotchedRectangle(),
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isSelected: _selectedNavIndex == 0,
                  onTap: () => setState(() => _selectedNavIndex = 0),
                ),
                _NavItem(
                  icon: Icons.map_outlined,
                  label: 'Map',
                  isSelected: _selectedNavIndex == 1,
                  onTap: () => setState(() => _selectedNavIndex = 1),
                ),
                const SizedBox(width: 52),
                _NavItem(
                  icon: Icons.favorite_border_rounded,
                  label: 'Favorites',
                  isSelected: _selectedNavIndex == 2,
                  onTap: () => _openFavorites(context),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  isSelected: _selectedNavIndex == 3,
                  onTap: () => setState(() => _selectedNavIndex = 3),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () {},
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 4,
      shape: const CircleBorder(),
      child: const Icon(Icons.add_rounded, size: 28),
    );
  }

  void _showFilterSheet(BuildContext context, HomeViewModel vm) {
    final colors = context.colors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Places',
              style: AppTextStyles.headlineMedium.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 20),
            ...PlaceFilter.values.map((filter) {
              final labels = {
                PlaceFilter.all: 'All Places',
                PlaceFilter.favorites: 'Favorites Only',
                PlaceFilter.recent: 'Recently Viewed',
              };
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  labels[filter]!,
                  style: AppTextStyles.titleMedium.copyWith(color: colors.textPrimary),
                ),
                trailing: vm.activeFilter == filter
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  vm.setFilter(filter);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : colors.textHint,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: isSelected ? AppColors.primary : colors.textHint,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

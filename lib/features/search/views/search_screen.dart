import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_color_scheme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/place_model.dart';
import '../../detail/views/place_detail_screen.dart';
import '../../detail/viewmodels/place_detail_viewmodel.dart';
import '../viewmodels/search_viewmodel.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
    _controller.addListener(() {
      context.read<SearchViewModel>().setQuery(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.cardBg,
      appBar: _buildSearchAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(height: 1, thickness: 1, color: context.colors.divider),
          _FiltersSection(),
          Divider(height: 1, thickness: 1, color: context.colors.divider),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  // ── App bar with embedded search field ───────────────────────────────────

  PreferredSizeWidget _buildSearchAppBar() {
    return AppBar(
      elevation: 0,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_rounded,
                color: context.colors.textPrimary, size: 22),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              style: AppTextStyles.titleMedium.copyWith(
                  color: context.colors.textPrimary),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search places...',
                hintStyle:
                    AppTextStyles.bodyMedium.copyWith(color: context.colors.textHint),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          // Animated clear button
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (_, value, __) => AnimatedOpacity(
              opacity: value.text.isNotEmpty ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 180),
              child: IconButton(
                icon: Icon(Icons.close_rounded,
                    color: context.colors.textHint, size: 20),
                onPressed: () {
                  _controller.clear();
                  context.read<SearchViewModel>().setQuery('');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Results list ─────────────────────────────────────────────────────────

  Widget _buildResults() {
    return Consumer<SearchViewModel>(
      builder: (context, vm, _) {
        final places = vm.filteredPlaces;

        if (places.isEmpty) {
          return _EmptyResults(query: vm.query);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: places.length,
          itemBuilder: (context, index) {
            final place = places[index];
            return _SearchResultTile(
              place: place,
              onTap: () => _openDetail(context, place, vm),
              onFavoriteTap: () => vm.toggleFavorite(place.id),
            );
          },
        );
      },
    );
  }

  void _openDetail(BuildContext context, Place place, SearchViewModel vm) {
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
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filters section
// ─────────────────────────────────────────────────────────────────────────────

class _FiltersSection extends StatelessWidget {
  const _FiltersSection();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Consumer<SearchViewModel>(
      builder: (context, vm, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filters header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: AppTextStyles.headlineMedium
                        .copyWith(color: colors.textPrimary),
                  ),
                  GestureDetector(
                    onTap: vm.clearAll,
                    child: Text(
                      'Clear All',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sort By
              Text(
                'Sort By',
                style:
                    AppTextStyles.titleMedium.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 8),
              _StyledDropdown<SortBy>(
                value: vm.draftSortBy,
                items: const [
                  DropdownMenuItem(
                    value: SortBy.recommended,
                    child: Text('Recommended'),
                  ),
                  DropdownMenuItem(
                    value: SortBy.nameAz,
                    child: Text('Name: A → Z'),
                  ),
                  DropdownMenuItem(
                    value: SortBy.nameZa,
                    child: Text('Name: Z → A'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) vm.setDraftSortBy(v);
                },
              ),
              const SizedBox(height: 16),

              // Show toggle
              Text(
                'Show',
                style:
                    AppTextStyles.titleMedium.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 8),
              _PillToggle(
                favoritesOnly: vm.draftFavoritesOnly,
                onChanged: vm.setDraftFavoritesOnly,
              ),
              const SizedBox(height: 16),

              // Region
              Text(
                'Region',
                style:
                    AppTextStyles.titleMedium.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 8),
              _StyledDropdown<String>(
                value: vm.draftRegion,
                items: [
                  const DropdownMenuItem(
                      value: '', child: Text('All Regions')),
                  ...vm.regions.map(
                    (r) => DropdownMenuItem(value: r, child: Text(r)),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) vm.setDraftRegion(v);
                },
              ),
              const SizedBox(height: 18),

              // Apply Filters button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    vm.applyFilters();
                    FocusScope.of(context).unfocus();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Apply Filters',
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Supporting widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StyledDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _StyledDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: context.colors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.divider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: context.colors.cardBg,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: context.colors.textSecondary,
          ),
          style: AppTextStyles.titleMedium.copyWith(
            color: context.colors.textPrimary,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _PillToggle extends StatelessWidget {
  final bool favoritesOnly;
  final ValueChanged<bool> onChanged;

  const _PillToggle({
    required this.favoritesOnly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PillButton(
          label: 'All',
          isSelected: !favoritesOnly,
          onTap: () => onChanged(false),
        ),
        const SizedBox(width: 10),
        _PillButton(
          label: 'Favorites',
          isSelected: favoritesOnly,
          onTap: () => onChanged(true),
        ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PillButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : context.colors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : context.colors.divider,
          ),
        ),
        child: Text(
          label,
          style: isSelected
              ? AppTextStyles.chipSelected
              : AppTextStyles.chipUnselected,
        ),
      ),
    );
  }
}

// ── Search result tile ────────────────────────────────────────────────────────

class _SearchResultTile extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const _SearchResultTile({
    required this.place,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            // Thumbnail
            Hero(
              tag: 'place-image-${place.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: place.imageUrl,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    width: 72,
                    height: 72,
                    color: context.colors.chipUnselectedBg,
                  ),
                  errorWidget: (_, __, ___) => Container(
                    width: 72,
                    height: 72,
                    color: context.colors.chipUnselectedBg,
                    child: Icon(Icons.image_not_supported_outlined,
                        color: context.colors.textHint, size: 28),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Name + country
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: context.colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    place.country,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: context.colors.textHint,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Favorite button
            GestureDetector(
              onTap: onFavoriteTap,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: anim,
                    child: child,
                  ),
                  child: Icon(
                    place.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(place.isFavorite),
                    color:
                        place.isFavorite ? AppColors.coral : context.colors.textHint,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty results state ───────────────────────────────────────────────────────

class _EmptyResults extends StatelessWidget {
  final String query;

  const _EmptyResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) => Text(
                query.isNotEmpty
                    ? 'No results for "$query"'
                    : 'No places match the current filters.',
                style: AppTextStyles.titleMedium
                    .copyWith(color: context.colors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

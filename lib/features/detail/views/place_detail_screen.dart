import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_color_scheme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/place_model.dart';
import '../../../data/models/weather_model.dart';
import '../viewmodels/place_detail_viewmodel.dart';

class PlaceDetailScreen extends StatefulWidget {
  final Place place;

  const PlaceDetailScreen({super.key, required this.place});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  bool _aboutExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlaceDetailViewModel>().loadWeather(widget.place.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    const imageHeight = 300.0;
    const overlap = 28.0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: context.colors.cardBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CircleButton(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: context.colors.textPrimary,
                    size: 22,
                  ),
                ),
                Consumer<PlaceDetailViewModel>(
                  builder: (context, vm, _) => _CircleButton(
                    onTap: vm.toggleFavorite,
                    color: vm.isFavorite ? AppColors.coral : null,
                    child: Icon(
                      vm.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: vm.isFavorite ? Colors.white : AppColors.coral,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Fixed hero image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: imageHeight,
            child: Hero(
              tag: 'place-image-${widget.place.id}',
              child: CachedNetworkImage(
                imageUrl: widget.place.imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    Container(color: context.colors.chipUnselectedBg),
                errorWidget: (_, __, ___) => Container(
                  color: context.colors.chipUnselectedBg,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: context.colors.textHint,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),

          // Gradient fade at bottom of image
          Positioned(
            top: imageHeight - 90,
            left: 0,
            right: 0,
            height: 90,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.25),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable content panel
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Spacer so initial position shows image with panel overlapping
                SizedBox(height: imageHeight - overlap),

                // White content card
                Container(
                  constraints: BoxConstraints(
                    minHeight:
                        MediaQuery.of(context).size.height - imageHeight + overlap,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.cardBg,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.shadow,
                        blurRadius: 20,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: _buildContent(topPadding),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildViewOnMapButton(),
    );
  }

  Widget _buildContent(double topPadding) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Place name
          Text(
            widget.place.name,
            style: AppTextStyles.headlineLarge.copyWith(
              fontSize: 26,
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),

          // Country row
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                widget.place.country,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),

          // Short description teaser
          if (widget.place.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              widget.place.description,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.colors.textSecondary,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: 22),

          // Weather card
          _buildWeatherCard(),

          const SizedBox(height: 20),

          // About the place (expandable)
          if (widget.place.description.isNotEmpty) _buildAboutSection(),
        ],
      ),
    );
  }

  // ── Weather card ──────────────────────────────────────────────────────────

  Widget _buildWeatherCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: title + live badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Weather',
                style: AppTextStyles.titleMedium.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
              _LiveBadge(),
            ],
          ),
          const SizedBox(height: 16),

          // AnimatedSwitcher for idle/loading → loaded → error
          Consumer<PlaceDetailViewModel>(
            builder: (context, vm, _) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _buildWeatherContent(vm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(PlaceDetailViewModel vm) {
    switch (vm.weatherState) {
      case WeatherState.idle:
      case WeatherState.loading:
        return const _WeatherShimmer(key: ValueKey('loading'));
      case WeatherState.loaded:
        return _WeatherDataWidget(
          key: const ValueKey('loaded'),
          data: vm.weatherData!,
        );
      case WeatherState.error:
        return _WeatherError(
          key: const ValueKey('error'),
          onRetry: () => vm.loadWeather(widget.place.name),
        );
    }
  }

  // ── About the place ───────────────────────────────────────────────────────

  Widget _buildAboutSection() {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row — tap to expand/collapse
          InkWell(
            onTap: () =>
                setState(() => _aboutExpanded = !_aboutExpanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'About the place',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _aboutExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // AnimatedSize for smooth expand/collapse
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            child: _aboutExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      widget.place.description,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }

  // ── View on Map button ────────────────────────────────────────────────────

  Widget _buildViewOnMapButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
        child: ElevatedButton.icon(
          onPressed: _openInMaps,
          icon: const Icon(Icons.map_outlined, size: 20),
          label: const Text('View on Map'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: AppTextStyles.titleMedium.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openInMaps() async {
    final query = Uri.encodeComponent(
      '${widget.place.name} ${widget.place.country}',
    );
    final uri =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Supporting widgets
// ─────────────────────────────────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  final Color? color;

  const _CircleButton({
    required this.onTap,
    required this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color ?? Colors.white.withOpacity(0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.green.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'Live',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Weather shimmer skeleton ─────────────────────────────────────────────────

class _WeatherShimmer extends StatefulWidget {
  const _WeatherShimmer({super.key});

  @override
  State<_WeatherShimmer> createState() => _WeatherShimmerState();
}

class _WeatherShimmerState extends State<_WeatherShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _box(double width, double height) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, __) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Color.lerp(
            context.colors.shimmerBase,
            context.colors.shimmerHighlight,
            _anim.value,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _box(72, 44),
            const SizedBox(width: 14),
            _box(48, 48),
          ],
        ),
        const SizedBox(height: 10),
        _box(110, 14),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _box(double.infinity, 40)),
            const SizedBox(width: 12),
            Expanded(child: _box(double.infinity, 40)),
            const SizedBox(width: 12),
            Expanded(child: _box(double.infinity, 40)),
          ],
        ),
      ],
    );
  }
}

// ── Weather loaded state ─────────────────────────────────────────────────────

class _WeatherDataWidget extends StatelessWidget {
  final WeatherData data;

  const _WeatherDataWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Temperature + icon
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${data.temperature.round()}°C',
              style: AppTextStyles.headlineLarge.copyWith(
                fontSize: 38,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: data.weatherCondition.color.withOpacity(0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                data.weatherCondition.icon,
                color: data.weatherCondition.color,
                size: 32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // Condition label
        Text(
          data.condition,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),

        const SizedBox(height: 18),

        // Stats row with dividers
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _WeatherStat(
                  label: 'Wind',
                  value: '${data.windSpeed.round()} km/h',
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.colors.divider,
              ),
              Expanded(
                child: _WeatherStat(
                  label: 'Humidity',
                  value: '${data.humidity}%',
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.colors.divider,
              ),
              Expanded(
                child: _WeatherStat(
                  label: 'Feels Like',
                  value: '${data.feelsLike.round()}°C',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeatherStat extends StatelessWidget {
  final String label;
  final String value;

  const _WeatherStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.titleMedium.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: context.colors.textHint,
          ),
        ),
      ],
    );
  }
}

// ── Weather error state ──────────────────────────────────────────────────────

class _WeatherError extends StatelessWidget {
  final VoidCallback onRetry;

  const _WeatherError({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Unable to load weather.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: onRetry,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: EdgeInsets.zero,
          ),
          child: Text('Retry', style: AppTextStyles.labelMedium),
        ),
      ],
    );
  }
}

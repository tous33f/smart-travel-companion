# Smart Travel Companion — Viva Guide

A complete explanation of the Flutter application, covering every file, every architectural decision, and every Flutter concept used.

---

## Table of Contents

1. [App Overview](#1-app-overview)
2. [Architecture — MVVM + Provider](#2-architecture--mvvm--provider)
3. [Project Structure](#3-project-structure)
4. [Dependencies (pubspec.yaml)](#4-dependencies-pubspecyaml)
5. [Entry Point — main.dart](#5-entry-point--maindart)
6. [Core Layer](#6-core-layer)
   - 6.1 [AppColors](#61-appcolors)
   - 6.2 [AppColorScheme — ThemeExtension](#62-appcolorscheme--themeextension)
   - 6.3 [AppTextStyles](#63-apptextstyles)
   - 6.4 [AppTheme](#64-apptheme)
   - 6.5 [ThemeViewModel](#65-themeviewmodel)
7. [Data Layer](#7-data-layer)
   - 7.1 [Place Model](#71-place-model)
   - 7.2 [WeatherData Model & WeatherCondition Enum](#72-weatherdata-model--weathercondition-enum)
   - 7.3 [ApiService](#73-apiservice)
   - 7.4 [WeatherService](#74-weatherservice)
   - 7.5 [PlacesRepository](#75-placesrepository)
8. [Features](#8-features)
   - 8.1 [Home Feature](#81-home-feature)
   - 8.2 [Search Feature](#82-search-feature)
   - 8.3 [Detail Feature](#83-detail-feature)
   - 8.4 [Favorites Feature](#84-favorites-feature)
9. [Key Flutter Concepts Used](#9-key-flutter-concepts-used)
10. [Data Flow — End-to-End](#10-data-flow--end-to-end)
11. [Common Viva Questions & Answers](#11-common-viva-questions--answers)

---

## 1. App Overview

**Smart Travel Companion** is a Flutter mobile application that lets users:

- Browse a curated list of popular travel destinations around the world.
- Search and filter destinations by name, country, or favourites.
- View a detailed page for each destination including a full description sourced from Wikipedia and **live weather data** from Open-Meteo.
- Save destinations as favourites and revisit them from a dedicated screen.
- Switch between **light and dark mode** at runtime.

The app consumes two external REST APIs with no API key required:
| API | Purpose |
|-----|---------|
| Wikipedia REST API (`/page/summary`) | Destination description + thumbnail image |
| Open-Meteo Geocoding + Forecast APIs | Real-time weather for each city |

---

## 2. Architecture — MVVM + Provider

The app follows the **MVVM (Model-View-ViewModel)** pattern with Flutter's `provider` package as the state management solution.

```
┌─────────────────────────────────────────────────────────┐
│  View  (Screens & Widgets)                              │
│  • Reads state through Consumer / context.read/watch    │
│  • Calls ViewModel methods on user interaction          │
├─────────────────────────────────────────────────────────┤
│  ViewModel  (ChangeNotifier)                            │
│  • Holds UI state (loading, error, data)                │
│  • Calls Repository / Service methods                   │
│  • Calls notifyListeners() to rebuild the View          │
├─────────────────────────────────────────────────────────┤
│  Repository                                             │
│  • Single point of access to data for each domain      │
│  • Delegates network calls to Services                  │
├─────────────────────────────────────────────────────────┤
│  Service  (ApiService, WeatherService)                  │
│  • Raw HTTP calls                                       │
│  • JSON parsing                                         │
│  • Returns domain models                               │
├─────────────────────────────────────────────────────────┤
│  Model  (Plain Dart classes)                            │
│  • Pure data — no Flutter dependencies (mostly)         │
└─────────────────────────────────────────────────────────┘
```

**Why MVVM + Provider?**
- Views are completely decoupled from business logic.
- ViewModels are easy to unit-test independently.
- `provider` is the officially recommended lightweight solution for this scale of app.

---

## 3. Project Structure

```
lib/
├── main.dart                        ← App entry point
│
├── core/                            ← Shared, app-wide utilities
│   ├── constants/
│   │   ├── app_colors.dart          ← Static colour palette
│   │   ├── app_color_scheme.dart    ← ThemeExtension (light + dark tokens)
│   │   └── app_text_styles.dart     ← Google Fonts text styles
│   ├── theme/
│   │   └── app_theme.dart           ← Material3 ThemeData builder
│   └── viewmodels/
│       └── theme_viewmodel.dart     ← Light/dark toggle state
│
├── data/                            ← Data access layer
│   ├── models/
│   │   ├── place_model.dart         ← Place data class
│   │   └── weather_model.dart       ← WeatherData + WeatherCondition enum
│   ├── services/
│   │   ├── api_service.dart         ← Wikipedia HTTP calls
│   │   └── weather_service.dart     ← Open-Meteo HTTP calls
│   └── repositories/
│       └── places_repository.dart   ← Mediates between ViewModel & Service
│
└── features/                        ← One folder per screen/feature
    ├── home/
    │   ├── viewmodels/home_viewmodel.dart
    │   ├── views/home_screen.dart
    │   └── widgets/
    │       ├── place_card_widget.dart
    │       ├── shimmer_card_widget.dart
    │       ├── filter_chips_widget.dart
    │       ├── search_bar_widget.dart
    │       ├── empty_state_widget.dart
    │       └── app_drawer.dart
    ├── search/
    │   ├── viewmodels/search_viewmodel.dart
    │   └── views/search_screen.dart
    ├── detail/
    │   ├── viewmodels/place_detail_viewmodel.dart
    │   └── views/place_detail_screen.dart
    └── favorites/
        └── views/favorites_screen.dart
```

---

## 4. Dependencies (pubspec.yaml)

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter` (SDK) | — | Core framework |
| `provider` | ^6.1.2 | State management (ChangeNotifier) |
| `http` | ^1.2.2 | REST API calls (Wikipedia, Open-Meteo) |
| `google_fonts` | ^6.2.1 | Poppins font throughout the app |
| `cached_network_image` | ^3.4.1 | Download, cache, and display images from URLs |
| `url_launcher` | ^6.3.0 | Opens external URLs (e.g., Google Maps) |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |
| `flutter_lints` | ^5.0.0 | Static analysis / code quality (dev) |

---

## 5. Entry Point — `main.dart`

```dart
void main() {
  runApp(const SmartTravelApp());
}
```

`runApp()` inflates the root widget and attaches it to the screen.

### `SmartTravelApp` — `StatelessWidget`

```dart
return MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => HomeViewModel()),
    ChangeNotifierProvider(create: (_) => ThemeViewModel()),
  ],
  child: Consumer<ThemeViewModel>(
    builder: (context, themeVm, _) => MaterialApp(
      title: 'Smart Travel Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeVm.themeMode,
      home: const HomeScreen(),
    ),
  ),
);
```

**Key Flutter concepts here:**

| Concept | Explanation |
|---------|-------------|
| `StatelessWidget` | Widget with no mutable state; its `build` method is called once (or when the parent changes). |
| `MultiProvider` | Registers multiple `ChangeNotifierProvider`s so every widget in the subtree can access them. |
| `ChangeNotifierProvider` | Creates and provides a `ChangeNotifier` to descendants; disposes it automatically when no longer needed. |
| `Consumer<T>` | Listens to a specific provider and rebuilds only its subtree when that provider calls `notifyListeners()`. |
| `MaterialApp` | Root widget that sets up navigation, theme, localisation, and the widget tree. |
| `themeMode: themeVm.themeMode` | Binds the Material theme to the ViewModel's state, enabling runtime dark/light toggle. |

---

## 6. Core Layer

### 6.1 `AppColors`

```dart
class AppColors {
  AppColors._();          // private constructor → not instantiable
  static const Color primary = Color(0xFF6C63FF);  // purple
  static const Color coral   = Color(0xFFFF6B6B);  // like/favorite
  ...
}
```

A simple **static constant class**. Using `Color(0xFFRRGGBB)` with a private constructor and only `static const` members prevents instantiation and ensures zero runtime overhead (compile-time constants).

---

### 6.2 `AppColorScheme` — `ThemeExtension`

This is one of the most important architectural decisions in the app.

**Problem:** Material3's `ColorScheme` does not have slots for custom tokens like `shimmerBase`, `searchBg`, or `drawerHeaderBg`.

**Solution:** Flutter's `ThemeExtension<T>` API lets you attach custom data to `ThemeData` and retrieve it anywhere via `Theme.of(context).extension<AppColorScheme>()`.

```dart
@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  final Color background;
  final Color cardBg;
  final Color shimmerBase;
  final Color shimmerHighlight;
  // ... 14 custom tokens total

  static const light = AppColorScheme(background: Color(0xFFF8FAFC), ...);
  static const dark  = AppColorScheme(background: Color(0xFF0F172A), ...);

  @override
  AppColorScheme copyWith({...}) { ... }

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) { ... }
}
```

**Extension method for ergonomic access:**
```dart
extension AppColorSchemeX on BuildContext {
  AppColorScheme get colors =>
      Theme.of(this).extension<AppColorScheme>()!;
}
```

This means any widget can simply write `context.colors.cardBg` — automatically correct for both light and dark mode.

---

### 6.3 `AppTextStyles`

```dart
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get headlineLarge => GoogleFonts.poppins(
        fontSize: 22, fontWeight: FontWeight.w700);
  ...
}
```

- Uses `GoogleFonts.poppins(...)` from the `google_fonts` package to apply Poppins font consistently.
- Static getters (not `const`) because `GoogleFonts` creates a new object each call.
- Colors are **not** embedded here — they are applied at widget level with `.copyWith(color: context.colors.textPrimary)` so they adapt to dark mode automatically.

---

### 6.4 `AppTheme`

Builds two complete `ThemeData` objects: `lightTheme` and `darkTheme`.

```dart
static ThemeData _build({
  required Brightness brightness,
  required AppColorScheme colorExt,
  ...
}) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, ...),
    extensions: [colorExt],         // ← attaches AppColorScheme
    textTheme: GoogleFonts.poppinsTextTheme(...),
    appBarTheme: AppBarTheme(...),
    inputDecorationTheme: InputDecorationTheme(...),
    // ...
  );
}
```

**`useMaterial3: true`** opts into the latest Material Design 3 specifications (rounded corners, dynamic colour, updated components).

**`ColorScheme.fromSeed`** generates an entire harmonious colour palette from a single seed colour (`AppColors.primary` = purple).

---

### 6.5 `ThemeViewModel`

```dart
class ThemeViewModel extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
```

- Extends `ChangeNotifier` — Flutter's built-in observable class.
- `notifyListeners()` signals all registered `Consumer`s to rebuild.
- `ThemeMode` is a Flutter enum: `light`, `dark`, or `system`.

---

## 7. Data Layer

### 7.1 `Place` Model

```dart
class Place {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final String description;
  final bool isFavorite;

  const Place({...});

  Place copyWith({...}) => Place(...);  // immutable update pattern

  factory Place.fromTeleport({...}) => Place(...);  // named factory constructor
}
```

**Key design decisions:**

| Decision | Why |
|----------|-----|
| **All fields `final`** | Makes the model immutable — safe to share across widgets. |
| **`copyWith` method** | Produces a new instance with one field changed, preserving immutability. This is how `toggleFavorite` works — it replaces the old `Place` with a copy where `isFavorite` is flipped. |
| **`const` constructor** | Allows compile-time constant instances where all fields are known. |
| **Named factory constructor `Place.fromTeleport`** | Separates the creation logic for API-sourced data from the base constructor. |

---

### 7.2 `WeatherData` Model & `WeatherCondition` Enum

```dart
enum WeatherCondition {
  clearSky, mainlyClear, partlyCloudy, overcast,
  foggy, drizzle, rain, snow, showers, thunderstorm, unknown,
}

extension WeatherConditionX on WeatherCondition {
  IconData get icon { ... }   // returns a Material icon
  Color   get color { ... }  // returns a colour matching the weather
}

class WeatherData {
  final double temperature;
  final double feelsLike;
  final int    humidity;
  final double windSpeed;
  final String condition;
  final WeatherCondition weatherCondition;
}
```

**Flutter concept — Dart Extension Methods:**
The `WeatherConditionX` extension adds `icon` and `color` properties directly on the `WeatherCondition` enum without modifying the enum itself. This keeps the enum clean while co-locating the UI-related logic.

---

### 7.3 `ApiService`

Fetches a curated list of 14 travel destinations from the **Wikipedia REST API**.

```dart
Future<List<Place>> fetchPlaces() async {
  final results = await Future.wait(
    _destinations.map(
      (d) => _fetchPlaceDetail(name: d['name']!, country: d['country']!),
    ),
  );
  return results.whereType<Place>().toList();
}
```

**Key concepts:**

| Concept | Explanation |
|---------|-------------|
| `async` / `await` | Dart's mechanism for non-blocking asynchronous code. `async` marks a function as asynchronous; `await` pauses execution until a `Future` resolves. |
| `Future.wait(...)` | Takes a list of `Future`s and runs them **concurrently**, returning a list of results. All 14 API calls fire in parallel, not sequentially. |
| `.whereType<Place>()` | Filters the results list to only `Place` instances (removes `null` values returned for failed requests). |
| `.timeout(Duration(seconds: 12))` | Prevents the app from hanging indefinitely if the API is slow. |
| `headers: {'Accept': 'application/json'}` | Tells the Wikipedia API to return JSON. |

---

### 7.4 `WeatherService`

Fetches live weather in two steps:

**Step 1 — Geocoding:** Converts a city name (e.g., `"Tokyo"`) to latitude/longitude using `geocoding-api.open-meteo.com`.

**Step 2 — Weather:** Uses the coordinates to fetch current temperature, humidity, wind speed, and weather code from `api.open-meteo.com`.

```dart
Future<WeatherData> fetchWeather(String cityName) async {
  // Step 1
  final geoRes  = await http.get(Uri.parse('$_geoBase?name=${Uri.encodeComponent(cityName)}&count=1...'));
  final lat = (results[0]['latitude']  as num).toDouble();
  final lon = (results[0]['longitude'] as num).toDouble();

  // Step 2
  final weatherRes = await http.get(Uri.parse('$_weatherBase?latitude=$lat&longitude=$lon&current=...'));

  final (condition, weatherCondition) = _decodeWeatherCode(code);
  return WeatherData(...);
}
```

`_decodeWeatherCode` maps the numeric WMO weather codes (0–99) to the `WeatherCondition` enum using a series of range checks. The Dart record syntax `(String, WeatherCondition)` returns two values from one function call.

---

### 7.5 `PlacesRepository`

```dart
class PlacesRepository {
  final ApiService _apiService;

  PlacesRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<Place>> getPlaces() => _apiService.fetchPlaces();
}
```

**Repository Pattern:** Provides a single, clean interface between the ViewModel and the data source. The ViewModel never imports `ApiService` directly — it only knows about `PlacesRepository`. This makes it easy to swap the data source (e.g., from network to local database) without changing any ViewModel code.

**Constructor injection with default:** `ApiService? apiService` — if no service is passed, a default instance is created. This pattern enables **dependency injection** for unit testing (pass a mock service in tests).

---

## 8. Features

### 8.1 Home Feature

#### `HomeViewModel` — The most complex ViewModel

**State enums:**
```dart
enum PlaceFilter { all, favorites, recent }
enum ViewState    { idle, loading, loaded, error }
```

**Key state fields:**
```dart
ViewState        _viewState    = ViewState.idle;
String           _errorMessage = '';
List<Place>      _allPlaces    = [];
List<String>     _recentIds    = [];    // ordered list of recently viewed IDs
PlaceFilter      _activeFilter = PlaceFilter.all;
String           _searchQuery  = '';
Timer?           _debounceTimer;
```

**`visiblePlaces` computed getter:**
```dart
List<Place> get visiblePlaces {
  List<Place> base = /* filter by PlaceFilter */;
  if (_searchQuery.isNotEmpty) {
    base = base.where((p) => p.name.contains(q) || p.country.contains(q)).toList();
  }
  return base;
}
```
A computed property — no data is stored, it is calculated fresh every time from `_allPlaces`, `_activeFilter`, and `_searchQuery`. Very efficient because the source list is small.

**Debounced search:**
```dart
void onSearchChanged(String query) {
  _debounceTimer?.cancel();
  _debounceTimer = Timer(const Duration(milliseconds: 350), () {
    _searchQuery = query.trim();
    notifyListeners();
  });
}
```
Using `dart:async`'s `Timer` to delay the search rebuild by 350 ms after the user stops typing. This avoids rebuilding the list on every keystroke.

**`toggleFavorite` — immutable update:**
```dart
void toggleFavorite(String id) {
  final index = _allPlaces.indexWhere((p) => p.id == id);
  _allPlaces[index] = _allPlaces[index].copyWith(isFavorite: !_allPlaces[index].isFavorite);
  notifyListeners();
}
```

---

#### `HomeScreen` — `StatefulWidget`

`HomeScreen` is a `StatefulWidget` because it manages the `AnimatedList` key and the rendered-places list used to diff changes.

**Flutter concepts used:**

| Concept | Where used |
|---------|-----------|
| `StatefulWidget` + `State<T>` | Manages `_selectedNavIndex`, `_listKey`, `_renderedPlaces` |
| `initState()` | Triggers `loadPlaces()` after the first frame via `WidgetsBinding.instance.addPostFrameCallback` |
| `Consumer<HomeViewModel>` | Rebuilds the body whenever the ViewModel notifies |
| `Scaffold` | Provides the page structure: `appBar`, `drawer`, `body`, `bottomNavigationBar`, `floatingActionButton` |
| `AnimatedList` | List that animates item insertions and removals |
| `GlobalKey<AnimatedListState>` | Provides programmatic control over the AnimatedList |
| `RefreshIndicator` | Pull-to-refresh gesture that calls `vm.refresh()` |
| `BottomNavigationBar` | Tab bar at the bottom of the screen |
| `Drawer` | Slide-in side menu |
| `FloatingActionButton` | The centred FAB docked to the `BottomAppBar` |

**`_syncAnimatedList` algorithm:**

The `_syncAnimatedList` method diffs the old rendered list against the new one from the ViewModel and applies individual `insertItem` / `removeItem` calls so the `AnimatedList` animates smoothly:

1. Loop backwards through `_renderedPlaces`; call `removeItem` for any item not in `newPlaces`.
2. Loop through `newPlaces`; call `insertItem` for any item not yet in `_renderedPlaces`.
3. Update in-place mutations (e.g., `isFavorite` changed).

---

#### Home Widgets

**`PlaceCardWidget`**
- `StatefulWidget` with `SingleTickerProviderStateMixin` — provides a single `Ticker` for one `AnimationController`.
- `AnimationController` + scale animation creates a press-shrink effect (`lowerBound: 0.95`) on tap.
- `AnimatedBuilder` rebuilds only the scale wrapper, not the whole card.
- `Hero` widget wraps the image, enabling a shared-element transition to the detail screen.
- `CachedNetworkImage` downloads and caches the image; shows a `CircularProgressIndicator` as placeholder and an error icon if loading fails.

**`PlacesShimmer` (ShimmerCardWidget)**
- Implements a **skeleton loading screen** without any third-party shimmer package.
- Uses `AnimationController` with `..repeat(reverse: true)` to pulse continuously.
- `Color.lerp(shimmerBase, shimmerHighlight, _animation.value)` interpolates between two colours to create the shimmer wave.
- `NeverScrollableScrollPhysics` disables scrolling since it is overlaid over the real list.

**`HomeSearchBar`**
- Dual-mode widget: in **nav mode** (`onTap != null`) it acts as a read-only tap target that navigates to `SearchScreen`; in **edit mode** it is a fully functional `TextField` with a debounced listener.

**`FilterChipsRow`**
- Renders one `_FilterChip` per `PlaceFilter` enum value using `.map(...).toList()`.
- Highlights the selected chip with `AppColors.primary` background.

**`AppDrawer`**
- Uses `Drawer` + `Column` with an expandable `ListView` of `ListTile`-style items.
- The dark-mode toggle inside the drawer reads `ThemeViewModel` and calls `toggleTheme()`.
- Width is set to `78%` of screen width: `MediaQuery.of(context).size.width * 0.78`.

**`PlacesEmptyState`**
- Shown when the list is empty (no results, no favourites, or network error).
- Conditionally shows a "Retry" button only when `onRetry` is provided (i.e., only on error states).

---

### 8.2 Search Feature

#### `SearchViewModel`

Manages two separate tiers of filter state:

| State tier | Purpose |
|-----------|---------|
| **Draft** (`_draftSortBy`, `_draftFavoritesOnly`, `_draftRegion`) | Reflects user selections in the filter UI before confirming |
| **Applied** (`_appliedSortBy`, etc.) | Drives the actual results list |

Only `applyFilters()` promotes draft → applied. This prevents the results from jumping around while the user is still choosing filter options.

**`filteredPlaces` computed getter** applies in order:
1. Live text query filter
2. Applied favourites-only filter
3. Applied region (country) filter
4. Applied sort order

**`SortBy` enum:**
```dart
enum SortBy { recommended, nameAz, nameZa }
```

---

#### `SearchScreen`

- `StatefulWidget` that owns a `TextEditingController` and `FocusNode`.
- `initState()` calls `_focusNode.requestFocus()` after the first frame — keyboard opens automatically when the screen appears.
- The app bar embeds a `TextField` directly inside the `AppBar.title` slot for a native search experience.
- **Animated clear button:** Uses `ValueListenableBuilder<TextEditingValue>` to listen to the controller directly, wrapping the clear icon in `AnimatedOpacity` — fades in when text is present, fades out when empty.
- Results are shown in a `ListView.builder` — only visible items are built (lazy rendering).
- A `_FiltersSection` sits between the app bar and the results, containing dropdowns and toggles built from `Consumer<SearchViewModel>`.

---

### 8.3 Detail Feature

#### `PlaceDetailViewModel`

```dart
class PlaceDetailViewModel extends ChangeNotifier {
  bool _isFavorite;
  WeatherState _weatherState = WeatherState.idle;
  WeatherData? _weatherData;

  Future<void> loadWeather(String cityName) async { ... }
  void toggleFavorite() {
    _isFavorite = !_isFavorite;
    _onFavoriteTap();      // propagates change back to HomeViewModel
    notifyListeners();
  }
}
```

`_onFavoriteTap` is a `VoidCallback` injected at creation time. When the user taps the heart on the detail screen, it also calls `HomeViewModel.toggleFavorite(id)` — keeping both ViewModels in sync without them knowing about each other.

---

#### `PlaceDetailScreen`

The richest screen in the app. Key Flutter concepts:

**`extendBodyBehindAppBar: true`**
Allows the body (the hero image) to render behind the transparent app bar, creating a full-bleed header.

**`Stack` layout:**
```
Stack
├── Positioned — hero image (fixed at top, 300px tall)
├── Positioned — gradient overlay (fade from transparent to black at image bottom)
└── SingleChildScrollView
    └── Column
        ├── SizedBox (height = imageHeight - overlap)  ← pushes card below image
        └── Container (white card with rounded top corners)
            └── content (name, country, weather, description)
```

**Hero animation:**
```dart
Hero(
  tag: 'place-image-${widget.place.id}',
  child: CachedNetworkImage(...),
)
```
The `Hero` tag matches the one in `PlaceCardWidget`. Flutter automatically animates the image between the two screens during navigation.

**Weather card:**
- Reads `PlaceDetailViewModel.weatherState` via `Consumer`.
- Shows a `CircularProgressIndicator` while loading.
- On success, displays temperature, feels-like, humidity, wind speed, and a weather condition icon from `WeatherConditionX.icon` and `WeatherConditionX.color`.
- On error, shows a friendly error message.

**About section (expandable):**
- Uses `AnimatedCrossFade` to smoothly toggle between collapsed (3 lines) and expanded (full text) states.

**"View on Google Maps" button:**
- Uses `url_launcher` to open `https://www.google.com/maps/search/<PlaceName>` in the device's browser.
- `launchUrl(uri, mode: LaunchMode.externalApplication)` opens the link outside the app.

**System overlay style:**
```dart
systemOverlayStyle: SystemUiOverlayStyle.light
```
Forces the status bar icons (time, battery, signal) to be white so they are visible over the dark hero image.

---

### 8.4 Favorites Feature

#### `FavoritesScreen`

- A `StatelessWidget` — it has no local state of its own.
- Reads `HomeViewModel.favoritePlaces` via `Consumer<HomeViewModel>`.
- Renders a `ListView.builder` of `_FavoriteTile` widgets.
- Each tile shows a thumbnail (with `Hero` for navigation transition), name, and country.
- Tapping a tile navigates to `PlaceDetailScreen` with a newly created `PlaceDetailViewModel` scoped to that navigation route via `ChangeNotifierProvider` wrapping the `MaterialPageRoute`.
- Shows `_EmptyFavorites` (illustration + message) when the list is empty.

---

## 9. Key Flutter Concepts Used

### Widget Types

| Widget Type | Used by |
|-------------|---------|
| `StatelessWidget` | `SmartTravelApp`, `AppDrawer`, `FilterChipsRow`, `PlacesEmptyState`, `PlacesShimmer`, `FavoritesScreen` |
| `StatefulWidget` | `HomeScreen`, `PlaceCardWidget`, `PlaceDetailScreen`, `SearchScreen`, `HomeSearchBar`, `_ShimmerCard` |

### State Management

| Concept | Usage |
|---------|-------|
| `ChangeNotifier` | Base class for all ViewModels |
| `ChangeNotifierProvider` | Injects a ViewModel into the widget tree |
| `MultiProvider` | Registers multiple providers at root level |
| `Consumer<T>` | Subscribes a subtree to a provider; only that subtree rebuilds |
| `context.read<T>()` | Reads the provider once without subscribing (used in callbacks) |
| `context.watch<T>()` | Subscribes the current widget to a provider |
| `notifyListeners()` | Triggers a rebuild of all `Consumer`s |

### Navigation

| Concept | Usage |
|---------|-------|
| `Navigator.of(context).push(...)` | Push a new screen onto the navigation stack |
| `Navigator.of(context).pop()` | Return to the previous screen |
| `MaterialPageRoute` | Creates a platform-specific slide transition between screens |
| `ChangeNotifierProvider` wrapping `MaterialPageRoute` | Scopes a ViewModel to a single route — auto-disposed when the route is popped |

### Animations

| Concept | Usage |
|---------|-------|
| `AnimationController` | Controls the playback of an animation (forward, reverse, repeat) |
| `SingleTickerProviderStateMixin` | Provides a `Ticker` to a `StatefulWidget` for exactly one `AnimationController` |
| `AnimatedBuilder` | Efficiently rebuilds only the widget subtree that depends on the animation |
| `Transform.scale` | Applies a scale transform driven by the `AnimationController` (card press effect) |
| `AnimatedList` | `ListView` that animates insertions and removals |
| `SizeTransition` / `FadeTransition` | Animate item removal in `AnimatedList` |
| `AnimatedOpacity` | Smoothly fades the clear-button in/out in the search bar |
| `AnimatedCrossFade` | Transitions between two widgets (collapsed/expanded text) |
| `Hero` | Shared-element transition between screens using a matching `tag` |
| `Color.lerp` | Interpolates between two colours for the shimmer effect |
| `CurvedAnimation` | Wraps an `AnimationController` with an easing curve (e.g., `Curves.easeInOut`) |

### Layout & UI

| Concept | Usage |
|---------|-------|
| `Scaffold` | Page template: `appBar`, `drawer`, `body`, `bottomNavigationBar`, `floatingActionButton` |
| `Stack` + `Positioned` | Overlapping layers in `PlaceDetailScreen` (image + card) |
| `SingleChildScrollView` | Scrollable column in the detail screen |
| `ListView.builder` | Lazy-built scrollable list (only builds visible items) |
| `AnimatedList` | Animated-insert/remove list in `HomeScreen` |
| `RefreshIndicator` | Pull-to-refresh wrapper |
| `BottomNavigationBar` | Tab bar |
| `Drawer` | Slide-in side menu |
| `FloatingActionButton` | Centred FAB docked to the bottom bar |
| `AppBar` | Top app bar (with embedded search in `SearchScreen`) |
| `Hero` | Shared image transition between card and detail |
| `ClipRRect` | Clips a widget to a rounded rectangle (image corners) |
| `MediaQuery.of(context)` | Reads screen dimensions and padding (safe area, etc.) |
| `SafeArea` | Insets content to avoid OS overlays (notch, status bar) |

### Async & Data

| Concept | Usage |
|---------|-------|
| `async` / `await` | All network calls in services |
| `Future<T>` | Return type of all async functions |
| `Future.wait(...)` | Concurrent parallel execution of multiple Futures |
| `Timer` | Debounce search query updates |
| `jsonDecode` | Parses HTTP response bodies from JSON |
| `Uri.encodeComponent` | URL-encodes city names safely |
| `.timeout(Duration(...))` | Guards against hanging HTTP calls |

### Theme & Styling

| Concept | Usage |
|---------|-------|
| `ThemeData` | Material3 theme object |
| `ThemeExtension<T>` | Custom colour tokens attached to `ThemeData` |
| `ColorScheme.fromSeed` | Auto-generates harmonious colours from a seed |
| `useMaterial3: true` | Enables Material Design 3 |
| `ThemeMode` | Enum: `light`, `dark`, `system` |
| `GoogleFonts.poppins` | Poppins font from the `google_fonts` package |
| `BoxDecoration` | Background colour, border radius, shadows |
| `BoxShadow` | Drop shadow on cards |
| `LinearGradient` | Gradient overlay on the hero image |
| `SystemUiOverlayStyle` | Controls status bar icon colours |
| `extendBodyBehindAppBar` | Body renders behind transparent app bar |

---

## 10. Data Flow — End-to-End

### Loading Places (Home Screen)

```
HomeScreen.initState()
  └─► HomeViewModel.loadPlaces()
        └─► PlacesRepository.getPlaces()
              └─► ApiService.fetchPlaces()
                    └─► Future.wait([Wikipedia API × 14])
                          └─► List<Place?>
                    ◄── whereType<Place>() → List<Place>
              ◄── List<Place>
        ◄── _allPlaces = places
            _viewState = ViewState.loaded
            notifyListeners()
  Consumer<HomeViewModel> rebuilds
  HomeScreen._syncAnimatedList(vm.visiblePlaces)
  AnimatedList displays PlaceCardWidget items
```

### Toggle Favourite (from Home)

```
PlaceCardWidget  →  onFavoriteTap()
  └─► HomeViewModel.toggleFavorite(id)
        _allPlaces[index] = copyWith(isFavorite: true)
        notifyListeners()
  Consumer<HomeViewModel> rebuilds
  PlaceCardWidget re-renders with updated heart icon
```

### Open Detail Screen

```
HomeScreen taps PlaceCardWidget
  └─► Navigator.push(MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => PlaceDetailViewModel(
            initialIsFavorite: place.isFavorite,
            onFavoriteTap: () => homeVm.toggleFavorite(place.id),
          ),
          child: PlaceDetailScreen(place: place),
        ),
      ))
  Hero animation plays (image flies from card to detail)
  PlaceDetailScreen.initState()
    └─► PlaceDetailViewModel.loadWeather(place.name)
          └─► WeatherService.fetchWeather(cityName)
                └─► Geocoding API → lat/lon
                └─► Forecast API  → weather data
          ◄── WeatherData
        _weatherState = WeatherState.loaded
        notifyListeners()
  Consumer<PlaceDetailViewModel> rebuilds weather card
```

---

## 11. Common Viva Questions & Answers

**Q: What is the difference between `StatelessWidget` and `StatefulWidget`?**

A: A `StatelessWidget` has no mutable state — its `build` method produces the same output for the same input. A `StatefulWidget` has a companion `State` object that can hold mutable data; calling `setState()` (or, in this app, `notifyListeners()` via Provider) triggers a rebuild.

---

**Q: Why did you use Provider instead of setState?**

A: `setState` only rebuilds the widget that calls it and its subtree. With Provider + `ChangeNotifier`, the state lives outside the widget tree and any registered `Consumer` anywhere in the tree can rebuild independently. This avoids prop-drilling (passing data down many widget levels) and keeps business logic out of widgets.

---

**Q: What is `ChangeNotifier` and how does it work?**

A: `ChangeNotifier` is a mixin/class from `flutter/foundation.dart`. Classes that extend it gain the `notifyListeners()` method. When called, it notifies all registered listeners (i.e., `Consumer`s and `context.watch` calls) to rebuild. `ChangeNotifierProvider` manages the lifecycle — it creates the notifier and disposes it when the widget is removed from the tree.

---

**Q: How does the Hero animation work?**

A: `Hero` widgets with the same `tag` across two screens are connected by the Flutter framework during a route transition. Flutter interpolates the position and size of the widget from the source screen to the destination screen over the animation duration. In this app, `'place-image-${place.id}'` is the tag, ensuring each card has a unique hero.

---

**Q: What is `ThemeExtension` and why did you use it?**

A: `ThemeExtension<T>` is a Flutter API that lets you attach arbitrary typed data to a `ThemeData` object. It's used here (`AppColorScheme`) because the standard `ColorScheme` doesn't have slots for custom tokens like `shimmerBase` or `searchBg`. The extension is registered in `ThemeData.extensions` and retrieved via `Theme.of(context).extension<AppColorScheme>()`.

---

**Q: How does the shimmer effect work without a library?**

A: An `AnimationController` repeats with `reverse: true`, cycling its value from 0.0 → 1.0 → 0.0. Inside `AnimatedBuilder`, `Color.lerp(shimmerBase, shimmerHighlight, animation.value)` interpolates between two grey shades, creating the pulsing skeleton effect.

---

**Q: What is `Future.wait` and why use it?**

A: `Future.wait` takes a list of `Future`s and runs them all concurrently (in parallel), returning a `Future<List<T>>` that completes when all of them have completed. Without it, fetching 14 Wikipedia pages sequentially would take ~14 × network_latency. In parallel, it takes approximately the time of the slowest single request.

---

**Q: How is the search debounced and why?**

A: A `dart:async` `Timer` is restarted every time the search text changes. If the user types another character before 350 ms elapses, the previous timer is cancelled and a new one starts. Only when 350 ms passes without a new character does the ViewModel update `_searchQuery` and call `notifyListeners()`. This prevents excessive rebuilds on every keystroke.

---

**Q: How does the detail screen stay in sync with the home screen's favourite state?**

A: When `PlaceDetailViewModel` is created (in `MaterialPageRoute`), it receives an `onFavoriteTap` callback that calls `HomeViewModel.toggleFavorite(id)`. When the user taps the heart on the detail screen, `PlaceDetailViewModel.toggleFavorite()` flips its own `_isFavorite` field **and** calls `_onFavoriteTap()`, propagating the change back to the `HomeViewModel`. Both ViewModels call `notifyListeners()`, so both screens update.

---

**Q: Why is `PlacesRepository` a separate class from `ApiService`?**

A: The Repository pattern decouples ViewModels from data sources. If the app needed to switch from a network API to a local SQLite database, only `PlacesRepository` (or a new implementation) would change — `HomeViewModel` remains untouched. It also makes testing easier: inject a mock repository into the ViewModel without needing network access.

---

**Q: What is `AnimatedList` and how is it different from `ListView.builder`?**

A: `ListView.builder` lazily builds a fixed list. `AnimatedList` is similar but maintains an internal list state that supports `insertItem` and `removeItem` operations with animation. In this app, when the filter changes, `_syncAnimatedList` diffs the old and new lists and calls these methods, producing smooth insertion and removal animations rather than an instant swap.

---

*End of Viva Guide*

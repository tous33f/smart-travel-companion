import 'package:flutter/foundation.dart';
import '../../../data/models/weather_model.dart';
import '../../../data/services/weather_service.dart';

enum WeatherState { idle, loading, loaded, error }

class PlaceDetailViewModel extends ChangeNotifier {
  PlaceDetailViewModel({
    required bool initialIsFavorite,
    required VoidCallback onFavoriteTap,
    WeatherService? weatherService,
  })  : _isFavorite = initialIsFavorite,
        _onFavoriteTap = onFavoriteTap,
        _weatherService = weatherService ?? WeatherService();

  final VoidCallback _onFavoriteTap;
  final WeatherService _weatherService;

  bool _isFavorite;
  WeatherState _weatherState = WeatherState.idle;
  WeatherData? _weatherData;

  bool get isFavorite => _isFavorite;
  WeatherState get weatherState => _weatherState;
  WeatherData? get weatherData => _weatherData;

  Future<void> loadWeather(String cityName) async {
    _weatherState = WeatherState.loading;
    notifyListeners();

    try {
      _weatherData = await _weatherService.fetchWeather(cityName);
      _weatherState = WeatherState.loaded;
    } catch (_) {
      _weatherState = WeatherState.error;
    }

    notifyListeners();
  }

  void toggleFavorite() {
    _isFavorite = !_isFavorite;
    _onFavoriteTap();
    notifyListeners();
  }
}

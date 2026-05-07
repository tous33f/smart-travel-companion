import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _geoBase =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const String _weatherBase = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherData> fetchWeather(String cityName) async {
    // Step 1: Geocode city name to lat/lon
    final geoRes = await http
        .get(
          Uri.parse(
            '$_geoBase?name=${Uri.encodeComponent(cityName)}'
            '&count=1&language=en&format=json',
          ),
        )
        .timeout(const Duration(seconds: 10));

    if (geoRes.statusCode != 200) {
      throw Exception('Geocoding failed: ${geoRes.statusCode}');
    }

    final geoData = jsonDecode(geoRes.body) as Map<String, dynamic>;
    final results = geoData['results'] as List?;
    if (results == null || results.isEmpty) {
      throw Exception('City not found: $cityName');
    }

    final lat = (results[0]['latitude'] as num).toDouble();
    final lon = (results[0]['longitude'] as num).toDouble();

    // Step 2: Fetch current weather
    final weatherRes = await http
        .get(
          Uri.parse(
            '$_weatherBase?latitude=$lat&longitude=$lon'
            '&current=temperature_2m,apparent_temperature,'
            'relative_humidity_2m,wind_speed_10m,weather_code'
            '&wind_speed_unit=kmh&temperature_unit=celsius',
          ),
        )
        .timeout(const Duration(seconds: 10));

    if (weatherRes.statusCode != 200) {
      throw Exception('Weather fetch failed: ${weatherRes.statusCode}');
    }

    final current =
        (jsonDecode(weatherRes.body) as Map<String, dynamic>)['current']
            as Map<String, dynamic>;

    final code = (current['weather_code'] as num).toInt();
    final (condition, weatherCondition) = _decodeWeatherCode(code);

    return WeatherData(
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      condition: condition,
      weatherCondition: weatherCondition,
    );
  }

  (String, WeatherCondition) _decodeWeatherCode(int code) {
    if (code == 0) return ('Clear Sky', WeatherCondition.clearSky);
    if (code == 1) return ('Mainly Clear', WeatherCondition.mainlyClear);
    if (code == 2) return ('Partly Cloudy', WeatherCondition.partlyCloudy);
    if (code == 3) return ('Overcast', WeatherCondition.overcast);
    if (code == 45 || code == 48) return ('Foggy', WeatherCondition.foggy);
    if (code >= 51 && code <= 57) return ('Drizzle', WeatherCondition.drizzle);
    if (code >= 61 && code <= 67) return ('Rain', WeatherCondition.rain);
    if (code >= 71 && code <= 77) return ('Snow', WeatherCondition.snow);
    if (code >= 80 && code <= 82) {
      return ('Rain Showers', WeatherCondition.showers);
    }
    if (code >= 95) return ('Thunderstorm', WeatherCondition.thunderstorm);
    return ('Unknown', WeatherCondition.unknown);
  }
}

import 'package:flutter/material.dart';

enum WeatherCondition {
  clearSky,
  mainlyClear,
  partlyCloudy,
  overcast,
  foggy,
  drizzle,
  rain,
  snow,
  showers,
  thunderstorm,
  unknown,
}

extension WeatherConditionX on WeatherCondition {
  IconData get icon {
    switch (this) {
      case WeatherCondition.clearSky:
      case WeatherCondition.mainlyClear:
        return Icons.wb_sunny_rounded;
      case WeatherCondition.partlyCloudy:
        return Icons.wb_cloudy_outlined;
      case WeatherCondition.overcast:
        return Icons.cloud_rounded;
      case WeatherCondition.foggy:
        return Icons.blur_on_rounded;
      case WeatherCondition.drizzle:
      case WeatherCondition.showers:
        return Icons.grain_rounded;
      case WeatherCondition.rain:
        return Icons.water_drop_rounded;
      case WeatherCondition.snow:
        return Icons.ac_unit_rounded;
      case WeatherCondition.thunderstorm:
        return Icons.flash_on_rounded;
      case WeatherCondition.unknown:
        return Icons.device_thermostat_rounded;
    }
  }

  Color get color {
    switch (this) {
      case WeatherCondition.clearSky:
      case WeatherCondition.mainlyClear:
        return const Color(0xFFF59E0B);
      case WeatherCondition.partlyCloudy:
        return const Color(0xFF94A3B8);
      case WeatherCondition.overcast:
        return const Color(0xFF64748B);
      case WeatherCondition.foggy:
        return const Color(0xFFB0BEC5);
      case WeatherCondition.drizzle:
      case WeatherCondition.showers:
        return const Color(0xFF60A5FA);
      case WeatherCondition.rain:
        return const Color(0xFF3B82F6);
      case WeatherCondition.snow:
        return const Color(0xFF7DD3FC);
      case WeatherCondition.thunderstorm:
        return const Color(0xFF6C63FF);
      case WeatherCondition.unknown:
        return const Color(0xFF94A3B8);
    }
  }
}

class WeatherData {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String condition;
  final WeatherCondition weatherCondition;

  const WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.weatherCondition,
  });
}

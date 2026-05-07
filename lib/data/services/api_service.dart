import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';

class ApiService {
  static const String _wikiBase =
      'https://en.wikipedia.org/api/rest_v1/page/summary';

  // Curated list of popular travel destinations with their countries.
  static const List<Map<String, String>> _destinations = [
    {'name': 'Amsterdam', 'country': 'Netherlands'},
    {'name': 'Bangkok', 'country': 'Thailand'},
    {'name': 'Barcelona', 'country': 'Spain'},
    {'name': 'Dubai', 'country': 'United Arab Emirates'},
    {'name': 'Istanbul', 'country': 'Turkey'},
    {'name': 'London', 'country': 'United Kingdom'},
    {'name': 'New York City', 'country': 'United States'},
    {'name': 'Paris', 'country': 'France'},
    {'name': 'Prague', 'country': 'Czech Republic'},
    {'name': 'Rome', 'country': 'Italy'},
    {'name': 'Singapore', 'country': 'Singapore'},
    {'name': 'Sydney', 'country': 'Australia'},
    {'name': 'Tokyo', 'country': 'Japan'},
    {'name': 'Vienna', 'country': 'Austria'},
  ];

  Future<List<Place>> fetchPlaces() async {
    final results = await Future.wait(
      _destinations.map(
        (d) => _fetchPlaceDetail(name: d['name']!, country: d['country']!),
      ),
    );
    return results.whereType<Place>().toList();
  }

  Future<Place?> _fetchPlaceDetail({
    required String name,
    required String country,
  }) async {
    try {
      final slug = name.replaceAll(' ', '_');
      final response = await http
          .get(
            Uri.parse('$_wikiBase/$slug'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final thumbnail = data['thumbnail'] as Map<String, dynamic>?;
      final imageUrl = thumbnail?['source'] as String? ?? '';

      if (imageUrl.isEmpty) return null;

      final description = (data['extract'] as String? ?? '').trim();

      return Place.fromTeleport(
        slug: slug.toLowerCase(),
        name: name,
        country: country,
        imageUrl: imageUrl,
        description: description,
      );
    } catch (_) {
      return null;
    }
  }
}

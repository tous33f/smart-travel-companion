import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';

class ApiService {
  static const String _baseUrl = 'https://api.teleport.org/api';
  static const int _fetchLimit = 14;

  Future<List<Place>> fetchPlaces() async {
    final listResponse = await http
        .get(Uri.parse('$_baseUrl/urban_areas/'))
        .timeout(const Duration(seconds: 15));

    if (listResponse.statusCode != 200) {
      throw Exception('Failed to fetch places: ${listResponse.statusCode}');
    }

    final listData = jsonDecode(listResponse.body) as Map<String, dynamic>;
    final items =
        (listData['_links']['ua:item'] as List).take(_fetchLimit).toList();

    final results = await Future.wait(
      items.map((item) => _fetchPlaceDetail(
            slug: _extractSlug(item['href'] as String),
            name: item['name'] as String,
          )),
    );

    return results.whereType<Place>().toList();
  }

  Future<Place?> _fetchPlaceDetail({
    required String slug,
    required String name,
  }) async {
    try {
      final responses = await Future.wait([
        http
            .get(Uri.parse('$_baseUrl/urban_areas/slug:$slug/images/'))
            .timeout(const Duration(seconds: 12)),
        http
            .get(Uri.parse('$_baseUrl/urban_areas/slug:$slug/'))
            .timeout(const Duration(seconds: 12)),
      ]);

      String imageUrl = '';
      String country = '';

      if (responses[0].statusCode == 200) {
        final imageData =
            jsonDecode(responses[0].body) as Map<String, dynamic>;
        final photos = imageData['photos'] as List?;
        if (photos != null && photos.isNotEmpty) {
          final image = photos[0]['image'] as Map<String, dynamic>;
          imageUrl = (image['web'] ?? image['mobile'] ?? '') as String;
        }
      }

      if (responses[1].statusCode == 200) {
        final detailData =
            jsonDecode(responses[1].body) as Map<String, dynamic>;
        final countries =
            (detailData['_links'] as Map<String, dynamic>)['ua:countries']
                as List?;
        if (countries != null && countries.isNotEmpty) {
          country = (countries[0]['name'] ?? '') as String;
        }
      }

      if (imageUrl.isEmpty) return null;

      return Place.fromTeleport(
        slug: slug,
        name: name,
        country: country,
        imageUrl: imageUrl,
      );
    } catch (_) {
      return null;
    }
  }

  String _extractSlug(String href) {
    final match = RegExp(r'slug:([^/]+)').firstMatch(href);
    return match?.group(1) ?? '';
  }
}

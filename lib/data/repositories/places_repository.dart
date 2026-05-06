import '../models/place_model.dart';
import '../services/api_service.dart';

class PlacesRepository {
  final ApiService _apiService;

  PlacesRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<Place>> getPlaces() => _apiService.fetchPlaces();
}

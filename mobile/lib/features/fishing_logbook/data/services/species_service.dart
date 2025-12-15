import 'package:dio/dio.dart';
import 'package:quanlytauca/core/network/dio_client.dart';
import '../models/species_model.dart';

/// Service for fetching species master data
class SpeciesService {
  final Dio _dio;

  SpeciesService({Dio? dio}) : _dio = dio ?? DioClient().dio;

  /// Fetch all species from API
  /// No authentication required (public master data)
  Future<List<SpeciesModel>> getAllSpecies() async {
    try {
      print('🐟 [SpeciesService] Fetching species list...');

      final response = await _dio.get('/species');

      final data = response.data['data'];
      final items = (data['items'] as List?) ?? [];

      final species = items
          .map((item) => SpeciesModel.fromJson(item as Map<String, dynamic>))
          .toList();

      print('✅ [SpeciesService] Loaded ${species.length} species');
      return species;
    } on DioException catch (e) {
      print('❌ [SpeciesService] DioException: ${e.message}');
      if (e.response != null) {
        throw Exception(
          'Failed to load species (${e.response?.statusCode}): ${e.response?.data?['message'] ?? e.message}',
        );
      }
      throw Exception('Network error loading species: ${e.message}');
    } catch (e) {
      print('❌ [SpeciesService] Error: $e');
      throw Exception('Error loading species: $e');
    }
  }

  /// Fetch species by code
  Future<SpeciesModel?> getSpeciesByCode(String code) async {
    try {
      final response = await _dio.get('/species/$code');
      final data = response.data['data'];
      return SpeciesModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null; // Species not found
      }
      throw Exception('Error fetching species: ${e.message}');
    }
  }
}

import 'package:dio/dio.dart';
import 'package:quanlytauca/core/network/dio_client.dart';

/// API datasource for trip operations
class TripApi {
  final Dio _dio = DioClient().dio;

  /// Create new trip planning request
  /// POST /trips/planning
  Future<Response> createTripPlanning(Map<String, dynamic> tripData) async {
    try {
      print('📤 Creating trip planning request...');
      final response = await _dio.post('/trips/planning', data: tripData);
      print('✅ Trip planning request created successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Create trip API error: ${e.message}');
      print('   Type: ${e.type}');
      rethrow;
    }
  }

  /// Get user's trip plans
  /// GET /trips/planning/me
  Future<Response> getMyTripsPlanning() async {
    try {
      print('📥 Fetching my trip planning...');
      final response = await _dio.get('/trips/planning/me');
      print('✅ Trip planning fetched successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Get trips API error: ${e.message}');
      print('   Type: ${e.type}');
      rethrow;
    }
  }

  /// Get trip by ID
  /// GET /trips/planning/:id
  Future<Response> getTripById(String id) async {
    try {
      print('📥 Fetching trip: $id');
      final response = await _dio.get('/trips/planning/$id');
      print('✅ Trip fetched successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Get trip API error: ${e.message}');
      rethrow;
    }
  }

  /// Update trip
  /// PUT /trips/planning/:id
  Future<Response> updateTrip(String id, Map<String, dynamic> tripData) async {
    try {
      print('🔄 Updating trip: $id');
      final response = await _dio.put('/trips/planning/$id', data: tripData);
      print('✅ Trip updated successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Update trip API error: ${e.message}');
      rethrow;
    }
  }

  /// Delete trip
  /// DELETE /trips/planning/:id
  Future<Response> deleteTrip(String id) async {
    try {
      print('🗑️ Deleting trip: $id');
      final response = await _dio.delete('/trips/planning/$id');
      print('✅ Trip deleted successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Delete trip API error: ${e.message}');
      rethrow;
    }
  }

  /// Update trip status (Start/Complete/Cancel)
  /// PATCH /trips/planning/:id/status
  Future<Response> updateTripStatus(String id, String tripStatus) async {
    try {
      print('🔄 Updating trip status: $id → $tripStatus');
      final response = await _dio.patch(
        '/trips/planning/$id/status',
        data: {'tripStatus': tripStatus},
      );
      print('✅ Trip status updated successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Update trip status API error: ${e.message}');
      rethrow;
    }
  }
}

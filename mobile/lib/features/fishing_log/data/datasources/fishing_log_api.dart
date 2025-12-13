import 'dart:io';
import 'package:dio/dio.dart';
import 'package:quanlytauca/core/network/dio_client.dart';

/// API datasource for fishing logs operations
class FishingLogApi {
  final Dio _dio = DioClient().dio;

  /// Create new fishing log entry
  /// POST /trips/fishing-logs
  /// Supports multipart upload with photo
  Future<Response> createFishingLog({
    required String tripId,
    String? speciesCode,
    double? catchWeightKg,
    double? latitude,
    double? longitude,
    required DateTime logTime,
    String? notes,
    File? photoFile,
  }) async {
    try {
      print('📤 Creating fishing log entry...');

      // Prepare FormData for multipart upload
      final formData = FormData.fromMap({
        'tripId': tripId,
        if (speciesCode != null) 'speciesCode': speciesCode,
        if (catchWeightKg != null) 'catchWeightKg': catchWeightKg.toString(),
        if (latitude != null) 'latitude': latitude.toString(),
        if (longitude != null) 'longitude': longitude.toString(),
        'logTime': logTime.toIso8601String(),
        if (notes != null) 'notes': notes,
      });

      // Add photo file if provided
      if (photoFile != null) {
        final fileName = photoFile.path.split('/').last;
        formData.files.add(
          MapEntry(
            'photo', // Field name expected by backend
            await MultipartFile.fromFile(photoFile.path, filename: fileName),
          ),
        );
        print('📸 Attaching photo: $fileName');
      }

      final response = await _dio.post('/trips/fishing-logs', data: formData);

      print('✅ Fishing log created successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Create fishing log API error: ${e.message}');
      print('   Type: ${e.type}');
      if (e.response != null) {
        print('   Status: ${e.response?.statusCode}');
        print('   Data: ${e.response?.data}');
      }
      rethrow;
    }
  }

  /// Get fishing logs by trip ID
  /// GET /trips/fishing-logs?tripId=xxx
  Future<Response> getFishingLogsByTrip(String tripId) async {
    try {
      print('📥 Fetching fishing logs for trip: $tripId');

      final response = await _dio.get(
        '/trips/fishing-logs',
        queryParameters: {'tripId': tripId},
      );

      print('✅ Fishing logs fetched successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Get fishing logs API error: ${e.message}');
      print('   Type: ${e.type}');
      if (e.response != null) {
        print('   Status: ${e.response?.statusCode}');
      }
      rethrow;
    }
  }

  /// Get fishing log by ID
  /// GET /trips/fishing-logs/:id
  Future<Response> getFishingLogById(String id) async {
    try {
      print('📥 Fetching fishing log: $id');

      final response = await _dio.get('/trips/fishing-logs/$id');

      print('✅ Fishing log fetched successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Get fishing log API error: ${e.message}');
      rethrow;
    }
  }

  /// Update fishing log
  /// PUT /trips/fishing-logs/:id
  Future<Response> updateFishingLog({
    required String id,
    String? tripId,
    String? speciesCode,
    double? catchWeightKg,
    double? latitude,
    double? longitude,
    DateTime? logTime,
    String? notes,
    File? photoFile,
  }) async {
    try {
      print('🔄 Updating fishing log: $id');

      final formData = FormData.fromMap({
        if (tripId != null) 'tripId': tripId,
        if (speciesCode != null) 'speciesCode': speciesCode,
        if (catchWeightKg != null) 'catchWeightKg': catchWeightKg.toString(),
        if (latitude != null) 'latitude': latitude.toString(),
        if (longitude != null) 'longitude': longitude.toString(),
        if (logTime != null) 'logTime': logTime.toIso8601String(),
        if (notes != null) 'notes': notes,
      });

      // Add photo file if provided
      if (photoFile != null) {
        final fileName = photoFile.path.split('/').last;
        formData.files.add(
          MapEntry(
            'photo',
            await MultipartFile.fromFile(photoFile.path, filename: fileName),
          ),
        );
      }

      final response = await _dio.put(
        '/trips/fishing-logs/$id',
        data: formData,
      );

      print('✅ Fishing log updated successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Update fishing log API error: ${e.message}');
      rethrow;
    }
  }

  /// Delete fishing log
  /// DELETE /trips/fishing-logs/:id
  Future<Response> deleteFishingLog(String id) async {
    try {
      print('🗑️ Deleting fishing log: $id');

      final response = await _dio.delete('/trips/fishing-logs/$id');

      print('✅ Fishing log deleted successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Delete fishing log API error: ${e.message}');
      rethrow;
    }
  }

  /// Get catch statistics report
  /// GET /trips/fishing-logs/reports/catch
  Future<Response> getCatchStatistics({
    String? tripId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      print('📊 Fetching catch statistics...');

      final queryParams = <String, dynamic>{};
      if (tripId != null) queryParams['tripId'] = tripId;
      if (startDate != null)
        queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();

      final response = await _dio.get(
        '/trips/fishing-logs/reports/catch',
        queryParameters: queryParams,
      );

      print('✅ Catch statistics fetched successfully');
      return response;
    } on DioException catch (e) {
      print('❌ Get catch statistics API error: ${e.message}');
      rethrow;
    }
  }
}

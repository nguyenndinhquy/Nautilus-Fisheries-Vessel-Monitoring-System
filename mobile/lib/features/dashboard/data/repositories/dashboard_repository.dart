import 'package:dio/dio.dart';
import 'package:quanlytauca/core/network/dio_client.dart';
import '../models/dashboard_stats_model.dart';

/// Repository for dashboard data
/// Uses Dio client with automatic Bearer token injection
class DashboardRepository {
  final Dio _dio;

  DashboardRepository({Dio? dio}) : _dio = dio ?? DioClient().dio;

  /// Get dashboard statistics from backend API
  ///
  /// Backend automatically gets userId from Bearer token,
  /// so we only need to pass vesselId as query parameter.
  ///
  /// @param vesselId - UUID of the vessel to get stats for
  /// @returns DashboardStatsModel with current stats
  /// @throws Exception if API call fails
  Future<DashboardStatsModel> getDashboardStats(String vesselId) async {
    try {
      final response = await _dio.get(
        '/dashboard',
        queryParameters: {'vesselId': vesselId},
      );

      // Backend returns: { status: 'success', data: {...} }
      final data = response.data['data'] ?? response.data;
      return DashboardStatsModel.fromJson(data);
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to load dashboard (${statusCode}): ${message ?? e.message}',
        );
      }
      throw Exception('Network error loading dashboard: ${e.message}');
    } catch (e) {
      throw Exception('Error loading dashboard stats: $e');
    }
  }

  // ==================== MOCK METHODS ====================
  // Keep for development/testing purposes

  /// Mock: Get dashboard statistics
  Future<DashboardStatsModel> getMockDashboardStats(String vesselId) async {
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();

    return DashboardStatsModel(
      activeTripCount: 1,
      totalTrips: 12,
      unreadNotifications: 2,
      expiringDocuments: 1,
      currentTripId: 'mock-trip-id',
      currentTripName: 'Chuyến đi vùng biển Tây Nam',
      currentTripStatus: 'in_progress',
      tripStartDate: now.subtract(const Duration(days: 3)),
      tripEndDate: now.add(const Duration(days: 5)),
      activeFishingSessions: 4,
      totalCatchWeight: 856.5,
    );
  }

  /// Mock: Get dashboard stats with no active trip
  Future<DashboardStatsModel> getMockDashboardStatsNoTrip(
    String vesselId,
  ) async {
    await Future.delayed(const Duration(seconds: 1));

    return DashboardStatsModel(
      activeTripCount: 0,
      totalTrips: 12,
      unreadNotifications: 5,
      expiringDocuments: 2,
      activeFishingSessions: 0,
      totalCatchWeight: 0.0,
    );
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_stats_model.dart';

class DashboardRepository {
  final String baseUrl;
  final http.Client client;

  DashboardRepository({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Get dashboard statistics
  Future<DashboardStatsModel> getDashboardStats(
    String vesselId,
    String userId,
  ) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/dashboard?vessel_id=$vesselId&user_id=$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DashboardStatsModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to load dashboard stats: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading dashboard stats: $e');
    }
  }

  // ==================== MOCK METHODS ====================

  /// Mock: Get dashboard statistics
  Future<DashboardStatsModel> getMockDashboardStats(
    String vesselId,
    String userId,
  ) async {
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();

    return DashboardStatsModel(
      activeTripCount: 1,
      totalTrips: 12,
      unreadNotifications: 2,
      expiringDocuments: 1,
      currentTripName: 'Chuyến đi vùng biển Tây Nam',
      currentTripStatus: 'IN_PROGRESS',
      tripStartDate: now.subtract(const Duration(days: 3)),
      tripEndDate: now.add(const Duration(days: 5)),
      activeFishingSessions: 4,
      totalCatchWeight: 856.5,
    );
  }

  /// Mock: Get dashboard stats with no active trip
  Future<DashboardStatsModel> getMockDashboardStatsNoTrip(
    String vesselId,
    String userId,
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

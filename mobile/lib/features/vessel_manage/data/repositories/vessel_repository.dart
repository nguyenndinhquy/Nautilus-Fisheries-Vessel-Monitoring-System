import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/vessel_model.dart';
import '../models/vessel_overview_model.dart';

class VesselRepository {
  final String baseUrl;
  final http.Client client;

  VesselRepository({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Get vessel details by ID
  Future<VesselModel> getVesselDetails(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return VesselModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to load vessel details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching vessel details: $e');
    }
  }

  /// Get vessel overview/statistics
  Future<VesselOverviewModel> getVesselOverview(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId/overview'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return VesselOverviewModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to load vessel overview: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching vessel overview: $e');
    }
  }

  /// Get mock vessel details for testing
  Future<VesselModel> getMockVesselDetails(String vesselId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    return VesselModel(
      id: vesselId,
      name: 'Tàu đánh cá 01',
      registrationNumber: '12345',
      ownerName: 'Nguyễn Văn A',
      length: 12.0,
      enginePower: 200,
      manufacturingYear: 2020,
    );
  }

  /// Get mock vessel overview for testing
  Future<VesselOverviewModel> getMockVesselOverview(String vesselId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    return VesselOverviewModel(
      vesselId: vesselId,
      vesselName: 'Tàu đánh cá 01',
      registrationNumber: '12345',
      totalDocuments: 4,
      totalCrew: 4,
      expiringDocuments: 1,
    );
  }
}

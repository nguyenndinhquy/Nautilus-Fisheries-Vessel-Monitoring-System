import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/vessel_model.dart';
import '../models/vessel_overview_model.dart';

import 'package:quanlytauca/core/services/token_service.dart';

class VesselRepository {
  final String baseUrl;
  final http.Client client;
  final TokenService? tokenService;

  VesselRepository({
    required this.baseUrl,
    http.Client? client,
    this.tokenService,
  }) : client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};
    if (tokenService != null) {
      final token = await tokenService!.getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  /// Get vessel details by ID
  Future<VesselModel> getVesselDetails(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return VesselModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception(
          'Failed to load vessel details: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching vessel details: $e');
    }
  }

  /// Get list of vessels
  Future<List<VesselModel>> getVessels({
    int limit = 10,
    int offset = 0,
    String? keyword,
  }) async {
    try {
      final queryParams = {
        'limit': limit.toString(),
        'offset': offset.toString(),
        if (keyword != null) 'keyword': keyword,
      };

      final uri = Uri.parse(
        '$baseUrl/api/vessels',
      ).replace(queryParameters: queryParams);

      final response = await client.get(uri, headers: await _getHeaders());

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        List<dynamic> items = [];

        if (decoded is List) {
          items = decoded;
        } else if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is List) {
            items = decoded['data'];
          } else if (decoded.containsKey('items') && decoded['items'] is List) {
            items = decoded['items'];
          } else {
            // If it's a map but doesn't have data/items list, maybe the map itself is a single item?
            // Or it's an empty result. Let's log and return empty.
            print('Warning: Unexpected JSON format for vessels list: $decoded');
          }
        }

        return items.map((item) => VesselModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load vessels: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching vessels: $e');
    }
  }

  /// Get vessels for current logged-in user (captain/owner)
  /// Returns list of vessels user has access to
  Future<List<VesselModel>> getMyVessels() async {
    try {
      // Try captain endpoint first
      final uri = Uri.parse('$baseUrl/api/vessels/captain/me/vessels');
      final response = await client.get(uri, headers: await _getHeaders());

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        List<dynamic> items = [];

        // Extract items from response
        if (decoded is List) {
          items = decoded;
        } else if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data') && decoded['data'] is List) {
            items = decoded['data'];
          } else if (decoded.containsKey('items') && decoded['items'] is List) {
            items = decoded['items'];
          }
        }

        // Parse vessel from assignment object
        // Backend returns assignments with nested vessel: { id: assignmentId, vessel: {...} }
        final vessels = items.map((item) {
          // Check if this is an assignment object with nested vessel
          if (item is Map<String, dynamic> && item.containsKey('vessel')) {
            final vesselData = item['vessel'];
            return VesselModel.fromJson(vesselData);
          } else {
            // Direct vessel object
            return VesselModel.fromJson(item);
          }
        }).toList();

        print('✅ Found ${vessels.length} vessel(s)');
        return vessels;
      } else if (response.statusCode == 404) {
        // Try owner endpoint as fallback
        final ownerUri = Uri.parse('$baseUrl/api/vessels');
        final ownerResponse = await client.get(
          ownerUri,
          headers: await _getHeaders(),
        );

        if (ownerResponse.statusCode == 200) {
          final dynamic decoded = json.decode(ownerResponse.body);
          List<dynamic> items = [];

          if (decoded is List) {
            items = decoded;
          } else if (decoded is Map<String, dynamic>) {
            if (decoded.containsKey('data') && decoded['data'] is List) {
              items = decoded['data'];
            }
          }

          final vessels = items
              .map((item) => VesselModel.fromJson(item))
              .toList();
          print('✅ Found ${vessels.length} vessel(s)');
          return vessels;
        }
      }

      throw Exception('Failed to load my vessels: ${response.statusCode}');
    } catch (e) {
      print('Error fetching my vessels: $e');
      throw Exception('Error fetching my vessels: $e');
    }
  }

  /// Get vessel overview/statistics
  /// This calls the main vessel detail endpoint and fetches crew/documents for counts
  Future<VesselOverviewModel> getVesselOverview(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'] ?? decoded;

        // Fetch crew count
        int totalCrew = 0;
        try {
          final crewResponse = await client.get(
            Uri.parse('$baseUrl/api/crew'),
            headers: await _getHeaders(),
          );
          if (crewResponse.statusCode == 200) {
            final crewData = json.decode(crewResponse.body);
            final crewList = crewData['data'] ?? [];
            totalCrew = (crewList as List).length;
          }
        } catch (e) {
          print('Error fetching crew count: $e');
        }

        // Fetch documents count
        int totalDocuments = 0;
        int expiringDocuments = 0;
        try {
          final docsResponse = await client.get(
            Uri.parse('$baseUrl/api/vessels/$vesselId/documents'),
            headers: await _getHeaders(),
          );
          if (docsResponse.statusCode == 200) {
            final docsData = json.decode(docsResponse.body);
            final docsList = docsData['data'] ?? [];
            totalDocuments = (docsList as List).length;

            // Count expiring documents (within 30 days)
            final now = DateTime.now();
            for (var doc in docsList) {
              if (doc['expiryDate'] != null || doc['expiry_date'] != null) {
                try {
                  final expiryDate = DateTime.parse(
                    doc['expiryDate'] ?? doc['expiry_date'],
                  );
                  final daysUntilExpiry = expiryDate.difference(now).inDays;
                  if (daysUntilExpiry >= 0 && daysUntilExpiry <= 30) {
                    expiringDocuments++;
                  }
                } catch (e) {
                  // Skip invalid dates
                }
              }
            }
          }
        } catch (e) {
          print('Error fetching documents count: $e');
        }

        // Create overview model from vessel data
        return VesselOverviewModel(
          vesselId: data['id'] ?? data['_id'] ?? vesselId,
          vesselName: data['vesselName'] ?? data['name'] ?? '',
          registrationNumber:
              data['vesselCode'] ?? data['registration_number'] ?? '',
          totalDocuments: totalDocuments,
          totalCrew: totalCrew,
          expiringDocuments: expiringDocuments,
        );
      } else {
        throw Exception(
          'Failed to load vessel overview: ${response.statusCode}',
        );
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

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import '../models/crew_member_model.dart';
import '../models/crew_role.dart'; // Import for toApiString extension

import 'package:quanlytauca/core/services/token_service.dart';
import 'package:quanlytauca/core/database/database_helper.dart';
import 'package:flutter/foundation.dart';

class CrewRepository {
  final String baseUrl;
  final http.Client client;
  final TokenService? tokenService;

  CrewRepository({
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

  /// Get all crew members for a specific vessel (OFFLINE-FIRST)
  Future<List<CrewMemberModel>> getCrewMembers(String vesselId) async {
    try {
      debugPrint(
        '📖 [CrewRepo] Fetching crew (offline-first) for vessel: $vesselId',
      );

      // Step 1: Try local database first
      final localCrew = await _getLocalCrew(vesselId);

      // Step 2: Check if data is stale (>24h)
      final needsSync = await _isCrewDataStale(vesselId);

      // Step 3: Background sync if needed (don't block UI)
      if (needsSync) {
        debugPrint('🔄 [CrewRepo] Data is stale, triggering background sync');
        _syncCrewInBackground(vesselId);
      }

      // Return local data immediately (offline-first)
      debugPrint(
        '✅ [CrewRepo] Returning ${localCrew.length} crew from local DB',
      );
      return localCrew;
    } catch (e) {
      debugPrint('❌ [CrewRepo] Error in offline-first getCrewMembers: $e');
      throw Exception('Error fetching crew members: $e');
    }
  }

  /// Force refresh crew data (bypass cache)
  Future<void> forceRefreshCrew(String vesselId) async {
    try {
      debugPrint('🔄 [CrewRepo] Force refreshing crew for vessel: $vesselId');
      final apiCrew = await _fetchCrewFromAPI(vesselId);
      await _saveCrewToLocal(apiCrew, vesselId);
      debugPrint('✅ [CrewRepo] Force refresh completed');
    } catch (e) {
      debugPrint('❌ [CrewRepo] Force refresh failed: $e');
      rethrow;
    }
  }

  // ========== PRIVATE HELPER METHODS ==========

  /// Get crew from local database
  Future<List<CrewMemberModel>> _getLocalCrew(String vesselId) async {
    try {
      final db = DatabaseHelper();
      final result = await db.getCrewByVessel(vesselId);
      return result.map((json) => CrewMemberModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('⚠️ [CrewRepo] Error fetching from local DB: $e');
      return []; // Return empty list if local DB fails
    }
  }

  /// Check if crew data is stale (>24h since last sync)
  Future<bool> _isCrewDataStale(String vesselId) async {
    try {
      final db = DatabaseHelper();
      final crew = await db.getCrewByVessel(vesselId);

      if (crew.isEmpty) {
        return true; // No data = stale
      }

      final lastSyncTimeStr = crew.first['lastSyncTime'] as String?;
      if (lastSyncTimeStr == null) {
        return true;
      }

      final lastSyncTime = DateTime.parse(lastSyncTimeStr);
      final hoursSinceSync = DateTime.now().difference(lastSyncTime).inHours;

      return hoursSinceSync > 24; // Stale if >24h
    } catch (e) {
      debugPrint('⚠️ [CrewRepo] Error checking stale data: $e');
      return true; // Assume stale if error
    }
  }

  /// Background sync (non-blocking)
  Future<void> _syncCrewInBackground(String vesselId) async {
    try {
      final apiCrew = await _fetchCrewFromAPI(vesselId);
      await _saveCrewToLocal(apiCrew, vesselId);
      debugPrint('✅ [CrewRepo] Background sync completed');
    } catch (e) {
      debugPrint('⚠️ [CrewRepo] Background sync failed (silent): $e');
      // Don't throw - this is background operation
    }
  }

  /// Fetch crew from API
  Future<List<CrewMemberModel>> _fetchCrewFromAPI(String vesselId) async {
    final response = await client.get(
      Uri.parse('$baseUrl/api/crew?vesselId=$vesselId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> crewList = data['data'] ?? data;
      return crewList.map((json) => CrewMemberModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load crew members: ${response.statusCode}');
    }
  }

  /// Save crew to local database
  Future<void> _saveCrewToLocal(
    List<CrewMemberModel> crewMembers,
    String vesselId,
  ) async {
    final db = DatabaseHelper();
    final now = DateTime.now().toIso8601String();

    // Clear old data
    await db.clearCrewByVessel(vesselId);

    // Insert new data
    for (var crew in crewMembers) {
      await db.upsertCrewMember({
        'id': crew.id,
        'vesselId': vesselId,
        'fullName': crew.name,
        'roleOnVessel': crew.position,
        'phone': crew.phone,
        'email': crew.email,
        'photoUrl': crew.photoUrl,
        'citizenId': crew.citizenId,
        'dateOfBirth': crew.dateOfBirth?.toIso8601String(),
        'address': crew.address,
        'certificationNumber': crew.certificationNumber,
        'lastSyncTime': now,
        'syncStatus': 1, // 1 = synced
      });
    }

    debugPrint('💾 [CrewRepo] Saved ${crewMembers.length} crew to local DB');
  }

  /// Get assigned captain (User Account) for a vessel
  Future<Map<String, dynamic>?> getAssignedCaptain(String vesselId) async {
    try {
      final response = await client.get(
        // CHANGED: URL to match Backend Standard /vessels/captain/:vesselId/captain
        Uri.parse('$baseUrl/api/vessels/captain/$vesselId/captain'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? data;
      } else if (response.statusCode == 404) {
        // No captain assigned yet
        return null;
      } else {
        throw Exception('Failed to load captain: ${response.statusCode}');
      }
    } catch (e) {
      // Return null if endpoint doesn't exist or captain not assigned
      return null;
    }
  }

  /// Delete a crew member
  Future<void> deleteCrewMember(String crewId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/crew/$crewId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete crew member: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting crew member: $e');
    }
  }

  /// Assign a crew member as the managing captain of the vessel
  Future<void> assignCaptain({
    required String vesselId,
    required String crewMemberId,
  }) async {
    try {
      // CHANGED: Method from PUT to POST to match Backend Standard
      final response = await client.post(
        // CHANGED: URL from /vessels/:id/captain to /vessels/captain/:vesselId/captain
        Uri.parse('$baseUrl/api/vessels/captain/$vesselId/captain'),
        headers: await _getHeaders(),
        body: json.encode({
          // CHANGED: Field name from crewMemberId to captainId to match Backend Standard
          'captainId': crewMemberId,
        }),
      );

      if (response.statusCode != 200 &&
          response.statusCode != 204 &&
          response.statusCode != 201) {
        throw Exception('Failed to assign captain: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error assigning captain: $e');
    }
  }

  /// Upload a photo to the server
  Future<String> uploadPhoto(File photoFile) async {
    try {
      final uri = Uri.parse('$baseUrl/api/upload');
      final request = http.MultipartRequest('POST', uri);

      if (tokenService != null) {
        final token = await tokenService!.getAccessToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }

      // Get file extension and content type
      final extension = path.extension(photoFile.path).toLowerCase();
      MediaType contentType;

      if (extension == '.jpg' || extension == '.jpeg') {
        contentType = MediaType('image', 'jpeg');
      } else if (extension == '.png') {
        contentType = MediaType('image', 'png');
      } else {
        throw Exception('Unsupported file type. Only JPG and PNG are allowed.');
      }

      // Add the file to the request
      final multipartFile = await http.MultipartFile.fromPath(
        'file', // Field name expected by the backend
        photoFile.path,
        contentType: contentType,
      );
      request.files.add(multipartFile);

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📤 Upload Photo Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        // Try different possible fields: url, fileUrl, path, data.url
        final photoUrl =
            data['url'] ??
            data['fileUrl'] ??
            data['path'] ??
            data['data']?['url'] ??
            data['data']?['fileUrl'];

        if (photoUrl == null) {
          throw Exception(
            'No URL returned from upload. Response: ${response.body}',
          );
        }
        return photoUrl;
      } else {
        throw Exception(
          'Failed to upload photo: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Upload error: $e');
      throw Exception('Error uploading photo: $e');
    }
  }

  /// Add a new crew member
  Future<CrewMemberModel> addCrewMember(
    String vesselId,
    CrewMemberModel member,
  ) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/crew'), // Changed from vessel-specific endpoint
        headers: await _getHeaders(),
        body: json.encode({
          ...member.toJsonForCreate(),
          'vessel_id': vesselId, // Include vesselId in the body
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return CrewMemberModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to add crew member: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding crew member: $e');
    }
  }

  /// Update an existing crew member
  Future<CrewMemberModel> updateCrewMember({
    required String vesselId,
    required String crewId,
    required CrewMemberModel member,
    File? photoFile,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/crew/$crewId');
      final request = http.MultipartRequest('PUT', uri);

      // Add authorization header
      if (tokenService != null) {
        final token = await tokenService!.getAccessToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }

      // Add text fields
      request.fields['fullName'] = member.name;
      request.fields['roleOnVessel'] = member.position;
      request.fields['phone'] = member.phone;
      if (member.email != null) {
        request.fields['email'] = member.email!;
      }
      if (member.emergencyContact != null) {
        request.fields['emergencyContact'] = member.emergencyContact!;
      }
      if (member.citizenId != null) {
        request.fields['citizenId'] = member.citizenId!;
      }
      if (member.address != null) {
        request.fields['address'] = member.address!;
      }
      if (member.certificationNumber != null) {
        request.fields['certificationNumber'] = member.certificationNumber!;
      }
      if (member.role != null) {
        request.fields['role'] = member.role!.toApiString();
      }
      request.fields['vessel_id'] = vesselId;

      // DEBUG: Log what we're sending
      print('🚀 UPDATE REQUEST:');
      print('   URL: ${request.url}');
      print('   Fields: ${request.fields}');
      print('   Has Photo: ${photoFile != null}');

      // Add photo file if provided
      if (photoFile != null) {
        final extension = path.extension(photoFile.path).toLowerCase();
        MediaType contentType;

        if (extension == '.jpg' || extension == '.jpeg') {
          contentType = MediaType('image', 'jpeg');
        } else if (extension == '.png') {
          contentType = MediaType('image', 'png');
        } else {
          throw Exception(
            'Unsupported file type. Only JPG and PNG are allowed.',
          );
        }

        final multipartFile = await http.MultipartFile.fromPath(
          'file',
          photoFile.path,
          contentType: contentType,
        );
        request.files.add(multipartFile);
      }

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // DEBUG: Log response details
      print('🔍 Update Crew Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');
      print('   Headers: ${response.headers}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return CrewMemberModel.fromJson(data['data'] ?? data);
      } else if (response.statusCode == 403) {
        // Parse error message from backend
        try {
          final errorData = json.decode(response.body);
          final errorMessage =
              errorData['message'] ?? errorData['error'] ?? 'Access denied';
          throw Exception('403 Forbidden: $errorMessage');
        } catch (_) {
          throw Exception(
            '403 Forbidden: You do not have permission to update this crew member',
          );
        }
      } else {
        throw Exception(
          'Failed to update crew member: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Error updating crew member: $e');
      throw Exception('Error updating crew member: $e');
    }
  }

  /// Remove a crew member (legacy method - use deleteCrewMember instead)
  Future<void> removeCrewMember(String vesselId, String memberId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/crew/$memberId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to remove crew member: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error removing crew member: $e');
    }
  }

  /// Get mock crew members for testing
  Future<List<CrewMemberModel>> getMockCrewMembers(String vesselId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    return [
      CrewMemberModel(
        id: '1',
        name: 'Trần Văn B',
        position: 'Thuyền trưởng',
        phone: '090-123-4567',
      ),
      CrewMemberModel(
        id: '2',
        name: 'Lê Thị C',
        position: 'Thuyền phó',
        phone: '091-234-5678',
      ),
      CrewMemberModel(
        id: '3',
        name: 'Phạm Văn D',
        position: 'Thủy thủ',
        phone: '092-345-6789',
      ),
      CrewMemberModel(
        id: '4',
        name: 'Nguyễn Thị E',
        position: 'Thủy thủ',
        phone: '093-456-7890',
      ),
    ];
  }

  /// Mock add crew member for testing
  Future<CrewMemberModel> mockAddCrewMember(
    String vesselId,
    CrewMemberModel member,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Return the member with a generated ID
    return CrewMemberModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: member.name,
      position: member.position,
      phone: member.phone,
      email: member.email,
      emergencyContact: member.emergencyContact,
      photoUrl: member.photoUrl, // Include photoUrl
    );
  }
}

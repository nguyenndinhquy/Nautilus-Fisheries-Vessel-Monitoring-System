import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fishing_session_model.dart';
import '../models/catch_record_model.dart';

class LogbookRepository {
  final String baseUrl;
  final http.Client client;

  LogbookRepository({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Get all fishing sessions for a trip
  Future<List<FishingSessionModel>> getSessions(String tripId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/trips/$tripId/sessions'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final sessions = (data['data'] as List)
            .map((s) => FishingSessionModel.fromJson(s))
            .toList();
        return sessions;
      } else {
        throw Exception('Failed to load sessions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading sessions: $e');
    }
  }

  /// Create a new fishing session
  Future<FishingSessionModel> createSession(FishingSessionModel session) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/sessions'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(session.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body);
        return FishingSessionModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to create session: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating session: $e');
    }
  }

  /// Update an existing session
  Future<FishingSessionModel> updateSession(
    String sessionId,
    FishingSessionModel session,
  ) async {
    try {
      final response = await client.put(
        Uri.parse('$baseUrl/api/sessions/$sessionId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(session.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return FishingSessionModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to update session: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating session: $e');
    }
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/sessions/$sessionId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete session: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting session: $e');
    }
  }

  /// Add a catch to a session
  Future<CatchRecord> addCatch(String sessionId, CatchRecord catch_) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/sessions/$sessionId/catches'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(catch_.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body);
        return CatchRecord.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to add catch: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding catch: $e');
    }
  }

  /// Update a catch record
  Future<CatchRecord> updateCatch(String catchId, CatchRecord catch_) async {
    try {
      final response = await client.put(
        Uri.parse('$baseUrl/api/catches/$catchId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(catch_.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CatchRecord.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to update catch: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating catch: $e');
    }
  }

  /// Delete a catch record
  Future<void> deleteCatch(String catchId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/catches/$catchId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete catch: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting catch: $e');
    }
  }

  /// End a fishing session (set endTime)
  Future<FishingSessionModel> endSession(String sessionId) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/api/sessions/$sessionId/end'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return FishingSessionModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to end session: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error ending session: $e');
    }
  }

  // ==================== MOCK METHODS ====================

  /// Mock: Get sessions for a trip
  Future<List<FishingSessionModel>> getMockSessions(String tripId) async {
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();
    
    return [
      // Today's session - active
      FishingSessionModel(
        id: '1',
        tripId: tripId,
        startTime: DateTime(now.year, now.month, now.day, 6, 30),
        latitude: 10.7769,
        longitude: 106.7009,
        notes: 'Sáng sớm, nước trong',
        catches: [
          CatchRecord(
            id: 'c1',
            sessionId: '1',
            speciesName: 'Cá ngừ',
            weight: 150.5,
            quantity: 12,
            grade: 'A',
          ),
          CatchRecord(
            id: 'c2',
            sessionId: '1',
            speciesName: 'Cá thu',
            weight: 80.0,
            quantity: 25,
            grade: 'B',
          ),
        ],
      ),
      
      // Yesterday afternoon - completed
      FishingSessionModel(
        id: '2',
        tripId: tripId,
        startTime: DateTime(now.year, now.month, now.day - 1, 14, 0),
        endTime: DateTime(now.year, now.month, now.day - 1, 18, 30),
        latitude: 10.775,
        longitude: 106.702,
        notes: 'Chiều, gió nhẹ',
        catches: [
          CatchRecord(
            id: 'c3',
            sessionId: '2',
            speciesName: 'Cá hồng',
            weight: 120.2,
            quantity: 30,
            grade: 'A',
          ),
          CatchRecord(
            id: 'c4',
            sessionId: '2',
            speciesName: 'Tôm hùm',
            weight: 45.0,
            quantity: 8,
            grade: 'A',
          ),
          CatchRecord(
            id: 'c5',
            sessionId: '2',
            speciesName: 'Mực ống',
            weight: 60.5,
            quantity: 50,
            grade: 'B',
          ),
        ],
      ),

      // Yesterday morning
      FishingSessionModel(
        id: '3',
        tripId: tripId,
        startTime: DateTime(now.year, now.month, now.day - 1, 5, 30),
        endTime: DateTime(now.year, now.month, now.day - 1, 10, 0),
        latitude: 10.778,
        longitude: 106.705,
        catches: [
          CatchRecord(
            id: 'c6',
            sessionId: '3',
            speciesName: 'Cá basa',
            weight: 220.0,
            quantity: 40,
            grade: 'B',
          ),
        ],
      ),

      // 2 days ago
      FishingSessionModel(
        id: '4',
        tripId: tripId,
        startTime: DateTime(now.year, now.month, now.day - 2, 7, 0),
        endTime: DateTime(now.year, now.month, now.day - 2, 12, 0),
        latitude: 10.780,
        longitude: 106.700,
        catches: [
          CatchRecord(
            id: 'c7',
            sessionId: '4',
            speciesName: 'Cá chẽm',
            weight: 95.5,
            quantity: 15,
          ),
          CatchRecord(
            id: 'c8',
            sessionId: '4',
            speciesName: 'Cá bạc má',
            weight: 75.0,
            quantity: 35,
          ),
          CatchRecord(
            id: 'c9',
            sessionId: '4',
            speciesName: 'Cá đối',
            weight: 110.0,
            quantity: 42,
          ),
        ],
      ),
    ];
  }

  /// Mock: Create session
  Future<FishingSessionModel> createMockSession(FishingSessionModel session) async {
    await Future.delayed(const Duration(seconds: 2));
    
    return session.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  /// Mock: End session
  Future<FishingSessionModel> endMockSession(
    String sessionId,
    FishingSessionModel currentSession,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return currentSession.copyWith(
      endTime: DateTime.now(),
    );
  }

  /// Mock: Delete session
  Future<void> deleteMockSession(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Success - no return
  }

  /// Mock: Add catch to session
  Future<CatchRecord> addMockCatch(String sessionId, CatchRecord catch_) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return catch_.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: sessionId,
    );
  }
}

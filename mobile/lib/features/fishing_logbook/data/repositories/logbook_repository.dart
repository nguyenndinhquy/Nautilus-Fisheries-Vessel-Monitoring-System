import 'dart:math';
import 'package:dio/dio.dart';
import 'package:quanlytauca/core/network/dio_client.dart';
import '../models/fishing_session_model.dart';
import '../models/catch_record_model.dart';

/// Repository for fishing logbook data
/// Uses Dio client with automatic Bearer token injection
class LogbookRepository {
  final Dio _dio;

  LogbookRepository({Dio? dio}) : _dio = dio ?? DioClient().dio;

  /// Get all fishing sessions for a trip
  ///
  /// Note: Backend uses individual fishing logs, this method groups them into sessions
  /// by location and time proximity for UI compatibility
  Future<List<FishingSessionModel>> getSessions(String tripId) async {
    try {
      print('🌐 [LogbookRepository] Fetching sessions for tripId: $tripId');
      final response = await _dio.get(
        '/trips/fishing-logs',
        queryParameters: {'tripId': tripId},
      );
      print('✅ [LogbookRepository] Response status: ${response.statusCode}');
      print(
        '📦 [LogbookRepository] Response data keys: ${response.data?.keys}',
      );

      // Backend returns: { status: 'success', data: { items: [...], total: N } }
      final data = response.data['data'];
      final logs = (data['items'] as List?) ?? [];

      if (logs.isEmpty) {
        return [];
      }

      // Sort logs by time (oldest first)
      final sortedLogs = List.from(logs);
      sortedLogs.sort((a, b) {
        final timeA = DateTime.parse(a['logTime'] ?? a['createdAt']);
        final timeB = DateTime.parse(b['logTime'] ?? b['createdAt']);
        return timeA.compareTo(timeB);
      });

      // Group logs into sessions using proximity logic
      final sessions = <FishingSessionModel>[];
      List<Map<String, dynamic>> currentGroup = [];

      for (var log in sortedLogs) {
        if (currentGroup.isEmpty) {
          currentGroup.add(log);
        } else {
          final lastLog = currentGroup.last;
          final lastTime = DateTime.parse(
            lastLog['logTime'] ?? lastLog['createdAt'],
          );
          final currentTime = DateTime.parse(
            log['logTime'] ?? log['createdAt'],
          );
          final timeDiff = currentTime.difference(lastTime).inMinutes;

          // Calculate distance between coordinates (Haversine)
          final lastLat = (lastLog['latitude'] as num).toDouble();
          final lastLon = (lastLog['longitude'] as num).toDouble();
          final currentLat = (log['latitude'] as num).toDouble();
          final currentLon = (log['longitude'] as num).toDouble();
          final distance = _calculateDistance(
            lastLat,
            lastLon,
            currentLat,
            currentLon,
          );

          // Group if within 60 minutes AND within 1km
          if (timeDiff <= 60 && distance <= 1.0) {
            currentGroup.add(log);
          } else {
            // Save current group as session
            sessions.add(_createSessionFromLogs(currentGroup, tripId));
            currentGroup = [log];
          }
        }
      }

      // Don't forget the last group
      if (currentGroup.isNotEmpty) {
        sessions.add(_createSessionFromLogs(currentGroup, tripId));
      }

      return sessions;
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to load sessions ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error loading sessions: ${e.message}');
    } catch (e) {
      throw Exception('Error loading sessions: $e');
    }
  }

  /// Calculate distance between two coordinates in km (Haversine formula)
  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * asin(sqrt(a));

    return earthRadiusKm * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180.0;

  /// Create a session model from a group of fishing logs
  FishingSessionModel _createSessionFromLogs(
    List<Map<String, dynamic>> logs,
    String tripId,
  ) {
    final firstLog = logs.first;
    final lastLog = logs.last;

    final catches = logs
        .map(
          (log) => CatchRecord(
            id: log['id'],
            sessionId: firstLog['id'], // Use first log ID as session ID
            speciesName: log['speciesCode'] ?? 'Unknown',
            weight: (log['catchWeightKg'] as num).toDouble(),
            quantity: null,
            grade: null,
          ),
        )
        .toList();

    return FishingSessionModel(
      id: firstLog['id'],
      tripId: tripId,
      startTime: DateTime.parse(firstLog['logTime'] ?? firstLog['createdAt']),
      endTime: logs.length > 1
          ? DateTime.parse(lastLog['logTime'] ?? lastLog['createdAt'])
          : null,
      latitude: (firstLog['latitude'] as num).toDouble(),
      longitude: (firstLog['longitude'] as num).toDouble(),
      notes: firstLog['notes'],
      catches: catches,
    );
  }

  /// Create a new fishing session
  ///
  /// Note: Converts session with multiple catches into individual fishing log entries
  /// in the backend. Returns a session model with backend-generated IDs.
  Future<FishingSessionModel> createSession(FishingSessionModel session) async {
    try {
      // If no catches, create at least one log entry
      if (session.catches.isEmpty) {
        throw Exception('Session must have at least one catch');
      }

      final createdCatches = <CatchRecord>[];

      // Create a fishing log for each catch
      for (var catch_ in session.catches) {
        final logData = {
          'tripId': session.tripId,
          'latitude': session.latitude,
          'longitude': session.longitude,
          'speciesCode': catch_.speciesName,
          'catchWeightKg': catch_.weight,
          'notes': session.notes,
          'logTime': session.startTime.toIso8601String(),
          if (session.notes != null) 'fishingMethod': null,
        };

        dynamic payload;
        if (catch_.localPhotoPath != null) {
          // Convert to FormData for upload
          final map = logData.map((k, v) => MapEntry(k, v.toString()));
          payload = FormData.fromMap({
            ...map,
            'image': await MultipartFile.fromFile(catch_.localPhotoPath!),
          });
        } else {
          payload = logData;
        }

        final response = await _dio.post('/trips/fishing-logs', data: payload);

        final created = response.data['data'];
        createdCatches.add(
          CatchRecord(
            id: created['id'],
            sessionId: created['id'],
            speciesName: created['speciesCode'] ?? catch_.speciesName,
            weight: (created['catchWeightKg'] as num).toDouble(),
            quantity: catch_.quantity,
            grade: catch_.grade,
            localPhotoPath: null, // Clear local path after upload
            photoUrl: created['photoUrl'],
          ),
        );
      }

      // Return session with first log's ID as session ID
      return session.copyWith(
        id: createdCatches.first.id,
        catches: createdCatches,
      );
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to create session ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error creating session: ${e.message}');
    } catch (e) {
      throw Exception('Error creating session: $e');
    }
  }

  /// Update an existing session
  ///
  /// Note: Updates the fishing log entry in the backend
  Future<FishingSessionModel> updateSession(
    String sessionId,
    FishingSessionModel session,
  ) async {
    try {
      // Update the primary fishing log
      final logData = {
        'tripId': session.tripId,
        'latitude': session.latitude,
        'longitude': session.longitude,
        'notes': session.notes,
        'logTime': session.startTime.toIso8601String(),
        // Can't update species/weight in bulk, would need separate calls
      };

      final response = await _dio.put(
        '/trips/fishing-logs/$sessionId',
        data: logData,
      );

      final updated = response.data['data'];
      return FishingSessionModel.fromJson(updated);
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to update session ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error updating session: ${e.message}');
    } catch (e) {
      throw Exception('Error updating session: $e');
    }
  }

  /// Delete a session
  ///
  /// Note: Deletes the fishing log entry from backend
  Future<void> deleteSession(String sessionId) async {
    try {
      await _dio.delete('/trips/fishing-logs/$sessionId');
      // Success - 200 or 204 response
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to delete session ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error deleting session: ${e.message}');
    } catch (e) {
      throw Exception('Error deleting session: $e');
    }
  }

  /// Add a catch to a session
  ///
  /// Note: Creates a new fishing log entry with the session's location
  Future<CatchRecord> addCatch(String sessionId, CatchRecord catch_) async {
    try {
      // CRITICAL: Fetch session first to get actual coordinates (no more 0,0!)
      final sessionResponse = await _dio.get('/trips/fishing-logs/$sessionId');
      final sessionData = sessionResponse.data['data'];

      final logData = {
        'tripId': sessionData['tripId'],
        'speciesCode': catch_.speciesName,
        'catchWeightKg': catch_.weight,
        'latitude': (sessionData['latitude'] as num).toDouble(),
        'longitude': (sessionData['longitude'] as num).toDouble(),
        'logTime': DateTime.now().toIso8601String(),
      };

      dynamic payload;
      if (catch_.localPhotoPath != null) {
        final map = logData.map((k, v) => MapEntry(k, v.toString()));
        payload = FormData.fromMap({
          ...map,
          'image': await MultipartFile.fromFile(catch_.localPhotoPath!),
        });
      } else {
        payload = logData;
      }

      final response = await _dio.post('/trips/fishing-logs', data: payload);

      final created = response.data['data'];
      return CatchRecord(
        id: created['id'],
        sessionId: sessionId,
        speciesName: created['speciesCode'] ?? catch_.speciesName,
        weight: (created['catchWeightKg'] as num).toDouble(),
        quantity: catch_.quantity,
        grade: catch_.grade,
      );
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to add catch ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error adding catch: ${e.message}');
    } catch (e) {
      throw Exception('Error adding catch: $e');
    }
  }

  /// Update a catch record
  ///
  /// Note: Updates the fishing log in backend
  Future<CatchRecord> updateCatch(String catchId, CatchRecord catch_) async {
    try {
      final logData = {
        'speciesCode': catch_.speciesName,
        'catchWeightKg': catch_.weight,
      };

      final response = await _dio.put(
        '/trips/fishing-logs/$catchId',
        data: logData,
      );

      final updated = response.data['data'];
      return CatchRecord(
        id: updated['id'],
        sessionId: catch_.sessionId,
        speciesName: updated['speciesCode'] ?? catch_.speciesName,
        weight: (updated['catchWeightKg'] as num).toDouble(),
        quantity: catch_.quantity,
        grade: catch_.grade,
      );
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to update catch ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error updating catch: ${e.message}');
    } catch (e) {
      throw Exception('Error updating catch: $e');
    }
  }

  /// Delete a catch record
  ///
  /// Note: Deletes the fishing log from backend
  Future<void> deleteCatch(String catchId) async {
    try {
      await _dio.delete('/trips/fishing-logs/$catchId');
      // Success - 200 or 204 response
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to delete catch ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error deleting catch: ${e.message}');
    } catch (e) {
      throw Exception('Error deleting catch: $e');
    }
  }

  /// End a fishing session (set endTime)
  ///
  /// Note: Backend doesn't have explicit "end" endpoint, this updates the log's timestamp
  Future<FishingSessionModel> endSession(String sessionId) async {
    try {
      // Update the fishing log with current time as end time
      final response = await _dio.put(
        '/trips/fishing-logs/$sessionId',
        data: {'logTime': DateTime.now().toIso8601String()},
      );

      final updated = response.data['data'];
      return FishingSessionModel.fromJson(updated);
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'];
        throw Exception(
          'Failed to end session ($statusCode): ${message ?? e.message}',
        );
      }
      throw Exception('Network error ending session: ${e.message}');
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
  Future<FishingSessionModel> createMockSession(
    FishingSessionModel session,
  ) async {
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

    return currentSession.copyWith(endTime: DateTime.now());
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

import 'package:dio/dio.dart';
import 'package:quanlytauca/features/trip_management/data/models/trip_model.dart';
import 'package:quanlytauca/features/trip_management/data/datasources/trip_api.dart';
import 'package:quanlytauca/core/database/database_helper.dart';

/// Repository for trip management with offline-first approach
class TripRepository {
  final TripApi _tripApi;
  final DatabaseHelper _databaseHelper;

  TripRepository({
    required TripApi tripApi,
    required DatabaseHelper databaseHelper,
  }) : _tripApi = tripApi,
       _databaseHelper = databaseHelper;

  /// Get trips with offline-first approach
  /// 1. Return cached data from SQLite immediately
  /// 2. Fetch from API in background (if online)
  /// 3. Update SQLite with fresh data
  Future<List<TripModel>> getTrips() async {
    print('🚢 Getting trips (offline-first)...');

    try {
      // 1. First, get cached data from SQLite
      final localTrips = await _getLocalTrips();
      print('📱 Found ${localTrips.length} trips in local cache');

      // 2. Try to fetch from API (async, don't block UI)
      _fetchAndUpdateFromApi();

      // 3. Return local data immediately
      return localTrips;
    } catch (e) {
      print('❌ Error getting trips: $e');
      // If SQLite fails, return empty list
      return [];
    }
  }

  /// Get trips from local database
  Future<List<TripModel>> _getLocalTrips() async {
    try {
      final tripMaps = await _databaseHelper.getAllTrips();
      return tripMaps.map((map) => TripModel.fromMap(map)).toList();
    } catch (e) {
      print('❌ Error fetching local trips: $e');
      return [];
    }
  }

  /// Fetch from API and update local database (background operation)
  Future<void> _fetchAndUpdateFromApi() async {
    try {
      print('🌐 Fetching trips from API...');
      final response = await _tripApi.getMyTripsPlanning();

      if (response.statusCode == 200) {
        // ✅ FIX: Handle {items, total} response structure
        final rawData = response.data['data'];
        List<dynamic> listJson = [];

        if (rawData is Map && rawData['items'] != null) {
          // Response has pagination: {items: [...], total: 5}
          listJson = rawData['items'];
          print('📊 Total trips available: ${rawData['total']}');
        } else if (rawData is List) {
          // Response is direct list (fallback for old API)
          listJson = rawData;
        }

        final apiTrips = listJson
            .map((json) => TripModel.fromJson(json))
            .toList();
        print('✅ Fetched ${apiTrips.length} trips from API');

        // Update local database
        for (var trip in apiTrips) {
          await _databaseHelper.insertTrip(trip.toMap());
        }

        print('💾 Local database updated with API data');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        print('⚠️ No internet connection, using cached data only');
      } else {
        print('❌ API error: ${e.message}');
      }
      // Don't throw - we already have local data
    } catch (e) {
      print('❌ Error fetching from API: $e');
      // Don't throw - we already have local data
    }
  }

  /// Create trip with offline-first approach
  /// - If online: Call API and save to SQLite with syncStatus = 1
  /// - If offline: Save to SQLite with syncStatus = 0 (pending sync)
  Future<Map<String, dynamic>> createTrip(TripModel trip) async {
    print('🆕 Creating trip...');

    try {
      // Try to call API first
      final response = await _tripApi.createTripPlanning(
        trip.toJsonForCreate(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success! Parse server response
        final serverData = response.data['data'];
        final createdTrip = TripModel.fromJson(serverData);

        print('✅ Trip created on server: ${createdTrip.id}');

        // Save to local database with syncStatus = 1 (synced)
        await _databaseHelper.insertTrip(createdTrip.toMap());

        return {
          'success': true,
          'trip': createdTrip,
          'message': 'Chuyến đi đã được tạo thành công',
          'isOffline': false,
        };
      } else {
        throw Exception('Unexpected status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // Check if it's a connection error (offline)
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        print('⚠️ Offline mode detected. Saving trip locally...');

        // Generate temporary ID for local storage
        final offlineTrip = trip.copyWith(
          id: 'offline_${DateTime.now().millisecondsSinceEpoch}',
          syncStatus: 0, // Not synced
        );

        // Save to local database
        await _databaseHelper.insertTrip(offlineTrip.toMap());

        print('💾 Trip saved locally, will sync when online');

        return {
          'success': true,
          'trip': offlineTrip,
          'message':
              'Không có kết nối. Chuyến đi đã được lưu và sẽ đồng bộ khi có mạng.',
          'isOffline': true,
        };
      } else {
        // Other API errors (validation, auth, etc.)
        print('❌ API error: ${e.response?.data}');

        String errorMessage = 'Không thể tạo chuyến đi';
        if (e.response?.data != null && e.response!.data['message'] != null) {
          errorMessage = e.response!.data['message'];
        }

        return {
          'success': false,
          'trip': null,
          'message': errorMessage,
          'isOffline': false,
        };
      }
    } catch (e) {
      print('❌ Unexpected error creating trip: $e');
      return {
        'success': false,
        'trip': null,
        'message': 'Lỗi không xác định: $e',
        'isOffline': false,
      };
    }
  }

  /// Sync unsynced trips (call this when connection is restored)
  Future<void> syncUnsyncedTrips() async {
    print('🔄 Syncing unsynced trips...');

    try {
      final unsyncedTrips = await _databaseHelper.getUnsyncedTrips();

      if (unsyncedTrips.isEmpty) {
        print('✅ No trips to sync');
        return;
      }

      print('📤 Found ${unsyncedTrips.length} trips to sync');

      for (var tripMap in unsyncedTrips) {
        final trip = TripModel.fromMap(tripMap);

        try {
          // Try to create on server
          final response = await _tripApi.createTripPlanning(
            trip.toJsonForCreate(),
          );

          if (response.statusCode == 200 || response.statusCode == 201) {
            final serverData = response.data['data'];
            final syncedTrip = TripModel.fromJson(serverData);

            // Delete old local record
            await _databaseHelper.deleteTrip(trip.id);

            // Insert new record with server ID and syncStatus = 1
            await _databaseHelper.insertTrip(syncedTrip.toMap());

            print('✅ Synced trip: ${trip.id} → ${syncedTrip.id}');
          }
        } catch (e) {
          print('❌ Failed to sync trip ${trip.id}: $e');
          // Continue with other trips
        }
      }

      print('✅ Sync completed');
    } catch (e) {
      print('❌ Error during sync: $e');
    }
  }

  /// Update trip
  Future<Map<String, dynamic>> updateTrip(TripModel trip) async {
    try {
      final response = await _tripApi.updateTrip(trip.id, trip.toJson());

      if (response.statusCode == 200) {
        final updatedTrip = TripModel.fromJson(response.data['data']);

        // Update local database
        await _databaseHelper.updateTrip(updatedTrip.toMap());

        return {
          'success': true,
          'trip': updatedTrip,
          'message': 'Cập nhật thành công',
        };
      } else {
        return {'success': false, 'message': 'Cập nhật thất bại'};
      }
    } on DioException catch (e) {
      String errorMessage = 'Lỗi kết nối';
      if (e.response?.data != null && e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      }

      return {'success': false, 'message': errorMessage};
    }
  }

  /// Start trip (APPROVED → IN_PROGRESS) using status endpoint
  Future<Map<String, dynamic>> startTrip(String tripId) async {
    try {
      print('▶️ Starting trip: $tripId');

      // ✅ FIX: Use PATCH /status endpoint instead of PUT
      final response = await _tripApi.updateTripStatus(tripId, 'in_progress');

      if (response.statusCode == 200) {
        final updatedTrip = TripModel.fromJson(response.data['data']);

        // Update local database
        await _databaseHelper.updateTrip(updatedTrip.toMap());

        print('✅ Trip started successfully');
        return {
          'success': true,
          'trip': updatedTrip,
          'message': 'Chuyến đi đã bắt đầu',
        };
      }

      throw Exception('Unexpected status code: ${response.statusCode}');
    } on DioException catch (e) {
      print('❌ Start trip error: ${e.message}');
      String errorMessage = 'Lỗi khi bắt đầu chuyến đi';
      if (e.response?.data != null && e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      }

      return {'success': false, 'message': errorMessage};
    } catch (e) {
      print('❌ Unexpected error: $e');
      return {'success': false, 'message': 'Lỗi không xác định: $e'};
    }
  }

  /// Complete trip (IN_PROGRESS → COMPLETED) using status endpoint
  Future<Map<String, dynamic>> completeTrip(
    String tripId, {
    DateTime? actualReturnTime,
  }) async {
    try {
      print('🏁 Completing trip: $tripId');

      // ✅ FIX: Use PATCH /status endpoint instead of PUT
      final response = await _tripApi.updateTripStatus(tripId, 'completed');

      if (response.statusCode == 200) {
        final updatedTrip = TripModel.fromJson(response.data['data']);

        // Update local database
        await _databaseHelper.updateTrip(updatedTrip.toMap());

        print('✅ Trip completed successfully');
        return {
          'success': true,
          'trip': updatedTrip,
          'message': 'Chuyến đi đã hoàn thành',
        };
      }

      throw Exception('Unexpected status code: ${response.statusCode}');
    } on DioException catch (e) {
      print('❌ Complete trip error: ${e.message}');
      String errorMessage = 'Lỗi khi hoàn thành chuyến đi';
      if (e.response?.data != null && e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      }

      return {'success': false, 'message': errorMessage};
    } catch (e) {
      print('❌ Unexpected error: $e');
      return {'success': false, 'message': 'Lỗi không xác định: $e'};
    }
  }

  /// Delete trip
  Future<Map<String, dynamic>> deleteTrip(String tripId) async {
    try {
      await _tripApi.deleteTrip(tripId);

      // Delete from local database
      await _databaseHelper.deleteTrip(tripId);

      return {'success': true, 'message': 'Xóa thành công'};
    } on DioException catch (e) {
      String errorMessage = 'Lỗi kết nối';
      if (e.response?.data != null && e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      }

      return {'success': false, 'message': errorMessage};
    }
  }

  /// Get single trip by ID (offline-first)
  Future<TripModel?> getTripById(String id) async {
    try {
      // Try local first
      final localTrip = await _databaseHelper.getTripById(id);
      if (localTrip != null) {
        return TripModel.fromMap(localTrip);
      }

      // If not found locally, try API
      final response = await _tripApi.getTripById(id);
      if (response.statusCode == 200) {
        final trip = TripModel.fromJson(response.data['data']);

        // Cache it
        await _databaseHelper.insertTrip(trip.toMap());

        return trip;
      }

      return null;
    } catch (e) {
      print('❌ Error getting trip by ID: $e');
      return null;
    }
  }

  /// Get unsynced trips for manual/auto sync
  Future<List<TripModel>> getUnsyncedTrips() async {
    try {
      final unsyncedMaps = await _databaseHelper.getUnsyncedTrips();
      final trips = unsyncedMaps.map((map) => TripModel.fromMap(map)).toList();
      print('✅ Found ${trips.length} unsynced trips');
      return trips;
    } catch (e) {
      print('❌ Error getting unsynced trips: $e');
      return [];
    }
  }

  /// Mark trips as synced (batch update)
  Future<void> markTripsAsSynced(List<String> tripIds) async {
    try {
      print('✅ Marking ${tripIds.length} trips as synced...');
      for (var id in tripIds) {
        await _databaseHelper.updateTripSyncStatus(id, 1);
      }
      print('✅ Trips marked as synced');
    } catch (e) {
      print('❌ Error marking trips as synced: $e');
      rethrow;
    }
  }
}

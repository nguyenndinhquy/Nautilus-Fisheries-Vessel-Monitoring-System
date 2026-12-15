import 'dart:io';
import 'package:dio/dio.dart';
import '../models/fishing_log_model.dart';
import '../datasources/fishing_log_api.dart';
import 'package:quanlytauca/core/database/database_helper.dart';

/// Repository for fishing log management with offline-first approach
class FishingLogRepository {
  final FishingLogApi _api;
  final DatabaseHelper _databaseHelper;

  FishingLogRepository({
    required FishingLogApi api,
    required DatabaseHelper databaseHelper,
  }) : _api = api,
       _databaseHelper = databaseHelper;

  /// Create fishing log with offline-first approach
  /// 1. Save to SQLite immediately (syncStatus = 0)
  /// 2. Return success to UI instantly
  /// 3. Sync to API in background
  Future<Map<String, dynamic>> createLog({
    required FishingLogModel log,
    File? photoFile,
  }) async {
    print('🆕 Creating fishing log (offline-first)...');

    try {
      // 1. Save to SQLite immediately with local photo path
      final localLog = log.copyWith(
        localPhotoPath: photoFile?.path,
        syncStatus: 0, // Not synced yet
      );

      await _databaseHelper.insertFishingLog(localLog.toMap());
      print('💾 Fishing log saved locally: ${localLog.id}');

      // 2. Return success immediately for smooth UX
      final result = {
        'success': true,
        'log': localLog,
        'message': 'Nhật ký đã được lưu',
        'isOffline': true,
      };

      // 3. Try to sync to API in background (don't await)
      _syncLogToApi(localLog, photoFile);

      return result;
    } catch (e) {
      print('❌ Error creating fishing log: $e');
      return {'success': false, 'message': 'Lỗi khi lưu nhật ký: $e'};
    }
  }

  /// Background sync to API (non-blocking)
  Future<void> _syncLogToApi(FishingLogModel log, File? photoFile) async {
    try {
      print('🔄 Background sync to API for log: ${log.id}');

      final response = await _api.createFishingLog(
        tripId: log.tripId,
        speciesCode: log.speciesCode,
        catchWeightKg: log.catchWeightKg,
        latitude: log.latitude,
        longitude: log.longitude,
        logTime: log.logTime,
        notes: log.notes,
        photoFile: photoFile,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success! Update local record with server data
        final serverData = response.data['data'];
        final syncedLog = FishingLogModel.fromJson(serverData);

        // Update SQLite: syncStatus = 1, add photoUrl from server
        await _databaseHelper.updateFishingLog(
          log.copyWith(syncStatus: 1, photoUrl: syncedLog.photoUrl).toMap(),
        );

        print('✅ Background sync successful for log: ${log.id}');
      }
    } on DioException catch (e) {
      // Network error - keep syncStatus = 0 for later retry
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        print('⚠️ No internet connection. Log will sync later: ${log.id}');
      } else {
        print('❌ API error during background sync: ${e.message}');
      }
      // Don't throw - let offline data remain
    } catch (e) {
      print('❌ Unexpected error during background sync: $e');
      // Don't throw - let offline data remain
    }
  }

  /// Get fishing logs with offline-first approach
  /// 1. Return local data immediately
  /// 2. Fetch from API in background to update
  Future<List<FishingLogModel>> getLogs(String tripId) async {
    print('📖 Getting fishing logs for trip: $tripId (offline-first)...');

    try {
      // 1. Get local data first
      final localLogs = await _getLocalLogs(tripId);
      print('📱 Found ${localLogs.length} logs in local cache');

      // 2. Fetch from API in background (don't block)
      _fetchAndUpdateFromApi(tripId);

      // 3. Return local data immediately
      return localLogs;
    } catch (e) {
      print('❌ Error getting logs: $e');
      return [];
    }
  }

  /// Get logs from local database
  Future<List<FishingLogModel>> _getLocalLogs(String tripId) async {
    try {
      final logMaps = await _databaseHelper.getFishingLogsByTrip(tripId);
      return logMaps.map((map) => FishingLogModel.fromMap(map)).toList();
    } catch (e) {
      print('❌ Error fetching local logs: $e');
      return [];
    }
  }

  /// Fetch from API and update local database (background operation)
  Future<void> _fetchAndUpdateFromApi(String tripId) async {
    try {
      print('🌐 Fetching logs from API for trip: $tripId');

      final response = await _api.getFishingLogsByTrip(tripId);

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        final apiLogs = data
            .map((json) => FishingLogModel.fromJson(json))
            .toList();

        print('✅ Fetched ${apiLogs.length} logs from API');

        // Update local database with fresh data
        for (var log in apiLogs) {
          await _databaseHelper.insertFishingLog(log.toMap());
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

  /// Sync all unsynced logs (call when connection is restored)
  Future<void> syncUnsyncedLogs() async {
    print('🔄 Syncing unsynced fishing logs...');

    try {
      final unsyncedLogs = await _databaseHelper.getUnsyncedFishingLogs();

      if (unsyncedLogs.isEmpty) {
        print('✅ No logs to sync');
        return;
      }

      print('📤 Found ${unsyncedLogs.length} logs to sync');

      for (var logMap in unsyncedLogs) {
        final log = FishingLogModel.fromMap(logMap);

        try {
          // Get photo file if exists
          File? photoFile;
          if (log.localPhotoPath != null) {
            photoFile = File(log.localPhotoPath!);
            if (!await photoFile.exists()) {
              photoFile = null;
            }
          }

          // Try to sync
          await _syncLogToApi(log, photoFile);
        } catch (e) {
          print('❌ Failed to sync log ${log.id}: $e');
          // Continue with other logs
        }
      }

      print('✅ Sync completed');
    } catch (e) {
      print('❌ Error during sync: $e');
    }
  }

  /// Update fishing log
  Future<Map<String, dynamic>> updateLog({
    required FishingLogModel log,
    File? photoFile,
  }) async {
    try {
      // Update local first
      await _databaseHelper.updateFishingLog(log.toMap());

      // Try to update on server
      final response = await _api.updateFishingLog(
        id: log.id,
        tripId: log.tripId,
        speciesCode: log.speciesCode,
        catchWeightKg: log.catchWeightKg,
        latitude: log.latitude,
        longitude: log.longitude,
        logTime: log.logTime,
        notes: log.notes,
        photoFile: photoFile,
      );

      if (response.statusCode == 200) {
        final updatedLog = FishingLogModel.fromJson(response.data['data']);
        await _databaseHelper.updateFishingLog(updatedLog.toMap());

        return {
          'success': true,
          'log': updatedLog,
          'message': 'Cập nhật thành công',
        };
      } else {
        return {'success': false, 'message': 'Cập nhật thất bại'};
      }
    } on DioException catch (e) {
      // If offline, keep local change
      if (e.type == DioExceptionType.connectionError) {
        return {
          'success': true,
          'log': log,
          'message': 'Đã lưu offline, sẽ đồng bộ khi có mạng',
        };
      }

      return {'success': false, 'message': 'Lỗi kết nối: ${e.message}'};
    }
  }

  /// Delete fishing log
  Future<Map<String, dynamic>> deleteLog(String logId) async {
    try {
      // Delete from API first
      await _api.deleteFishingLog(logId);

      // Delete from local database
      await _databaseHelper.deleteFishingLog(logId);

      return {'success': true, 'message': 'Xóa thành công'};
    } on DioException catch (e) {
      // If offline, delete locally anyway
      if (e.type == DioExceptionType.connectionError) {
        await _databaseHelper.deleteFishingLog(logId);
        return {'success': true, 'message': 'Đã xóa offline'};
      }

      return {'success': false, 'message': 'Lỗi kết nối: ${e.message}'};
    }
  }

  /// Get fishing log by ID (offline-first)
  Future<FishingLogModel?> getLogById(String id) async {
    try {
      // Try local first
      final localLog = await _databaseHelper.getFishingLogById(id);
      if (localLog != null) {
        return FishingLogModel.fromMap(localLog);
      }

      // If not found locally, try API
      final response = await _api.getFishingLogById(id);
      if (response.statusCode == 200) {
        final log = FishingLogModel.fromJson(response.data['data']);

        // Cache it
        await _databaseHelper.insertFishingLog(log.toMap());

        return log;
      }

      return null;
    } catch (e) {
      print('❌ Error getting log by ID: $e');
      return null;
    }
  }

  /// Get catch statistics
  Future<Map<String, dynamic>?> getCatchStatistics({
    String? tripId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _api.getCatchStatistics(
        tripId: tripId,
        startDate: startDate,
        endDate: endDate,
      );

      if (response.statusCode == 200) {
        return response.data['data'];
      }

      return null;
    } catch (e) {
      print('❌ Error getting catch statistics: $e');
      return null;
    }
  }

  /// Get unsynced logs for manual/auto sync
  Future<List<FishingLogModel>> getUnsyncedLogs() async {
    try {
      final unsyncedMaps = await _databaseHelper.getUnsyncedFishingLogs();
      final logs = unsyncedMaps
          .map((map) => FishingLogModel.fromMap(map))
          .toList();
      print('✅ Found ${logs.length} unsynced logs');
      return logs;
    } catch (e) {
      print('❌ Error getting unsynced logs: $e');
      return [];
    }
  }

  /// Mark logs as synced (batch update)
  Future<void> markLogsAsSynced(List<String> logIds) async {
    try {
      print('✅ Marking ${logIds.length} logs as synced...');
      for (var id in logIds) {
        await _databaseHelper.updateFishingLogSyncStatus(id, 1);
      }
      print('✅ Logs marked as synced');
    } catch (e) {
      print('❌ Error marking logs as synced: $e');
      rethrow;
    }
  }
}

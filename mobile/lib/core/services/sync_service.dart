import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import '../../features/trip_management/data/repositories/trip_repository.dart';
import '../../features/fishing_log/data/repositories/fishing_log_repository.dart';
import '../../features/trip_management/data/models/trip_model.dart';
import '../../features/fishing_log/data/models/fishing_log_model.dart';
import 'dart:io';

/// Centralized background sync service
/// Handles automatic synchronization when network is restored
class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final TripRepository? _tripRepository = null;
  final FishingLogRepository? _fishingLogRepository = null;

  // State management
  final _isSyncingController = StreamController<bool>.broadcast();
  Stream<bool> get isSyncingStream => _isSyncingController.stream;
  bool _isSyncing = false;

  // Connectivity
  StreamSubscription? _connectivitySubscription;
  bool _isInitialized = false;

  /// Initialize sync service with repositories
  /// Must be called once at app startup
  void init({
    required TripRepository tripRepository,
    required FishingLogRepository fishingLogRepository,
  }) {
    if (_isInitialized) {
      print('! SyncService already initialized');
      return;
    }

    // Store repositories using reflection workaround
    // Since we can't reassign final fields, we'll use a different approach
    _tripRepo = tripRepository;
    _logRepo = fishingLogRepository;

    // Listen to connectivity changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      _onConnectivityChanged(results);
    });

    _isInitialized = true;
    print('✅ SyncService initialized');
  }

  // Workaround for storing repositories
  TripRepository? _tripRepo;
  FishingLogRepository? _logRepo;

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    // Check if any connection is available
    final hasConnection = results.any(
      (result) =>
          result == ConnectivityResult.mobile ||
          result == ConnectivityResult.wifi,
    );

    if (hasConnection) {
      print('📡 Network connected! Triggering auto-sync...');
      // Trigger sync with a small delay to ensure connection is stable
      Future.delayed(const Duration(seconds: 2), () {
        syncData();
      });
    } else {
      print('📴 Network disconnected');
    }
  }

  /// Manual sync trigger
  /// Call this from UI sync buttons
  Future<SyncResult> syncData() async {
    if (_isSyncing) {
      print('⚠️ Sync already in progress, skipping...');
      return SyncResult(
        tripsSynced: 0,
        logsSynced: 0,
        errors: ['Sync already in progress'],
      );
    }

    if (_tripRepo == null || _logRepo == null) {
      print('❌ SyncService not initialized. Call init() first.');
      return SyncResult(
        tripsSynced: 0,
        logsSynced: 0,
        errors: ['SyncService not initialized'],
      );
    }

    _isSyncing = true;
    _isSyncingController.add(true);

    int tripsSynced = 0;
    int logsSynced = 0;
    List<String> errors = [];

    try {
      print('🔄 Starting sync...');

      // STEP A: Sync Trips
      try {
        final unsyncedTrips = await _tripRepo!.getUnsyncedTrips();
        if (unsyncedTrips.isNotEmpty) {
          print('📤 Syncing ${unsyncedTrips.length} trips...');
        }

        for (var trip in unsyncedTrips) {
          try {
            // Call API to create trip
            final result = await _tripRepo!.createTrip(trip);

            if (result['success'] == true) {
              // Mark as synced
              await _tripRepo!.markTripsAsSynced([trip.id]);
              tripsSynced++;
            } else {
              errors.add('Trip ${trip.id}: ${result['message']}');
            }
          } catch (e) {
            print('❌ Error syncing trip ${trip.id}: $e');
            errors.add('Trip ${trip.id}: $e');
            // Stop sync on network error
            if (e is DioException && _isNetworkError(e)) {
              print('⚠️ Network error detected, stopping sync');
              break;
            }
          }
        }
      } catch (e) {
        print('❌ Error in trip sync phase: $e');
        errors.add('Trip sync: $e');
      }

      // STEP B: Sync Fishing Logs
      try {
        final unsyncedLogs = await _logRepo!.getUnsyncedLogs();
        if (unsyncedLogs.isNotEmpty) {
          print('📤 Syncing ${unsyncedLogs.length} fishing logs...');
        }

        for (var log in unsyncedLogs) {
          try {
            // Get photo file if exists
            File? photoFile;
            if (log.localPhotoPath != null) {
              photoFile = File(log.localPhotoPath!);
              if (!await photoFile.exists()) {
                photoFile = null;
              }
            }

            // Call API to create log
            final result = await _logRepo!.createLog(
              log: log,
              photoFile: photoFile,
            );

            if (result['success'] == true) {
              // Mark as synced
              await _logRepo!.markLogsAsSynced([log.id]);
              logsSynced++;
            } else {
              errors.add('Log ${log.id}: ${result['message']}');
            }
          } catch (e) {
            print('❌ Error syncing log ${log.id}: $e');
            errors.add('Log ${log.id}: $e');
            // Stop sync on network error
            if (e is DioException && _isNetworkError(e)) {
              print('⚠️ Network error detected, stopping sync');
              break;
            }
          }
        }
      } catch (e) {
        print('❌ Error in log sync phase: $e');
        errors.add('Log sync: $e');
      }

      if (tripsSynced > 0 || logsSynced > 0) {
        print('✅ Sync completed: $tripsSynced trips, $logsSynced logs');
      }
    } catch (e) {
      print('❌ Fatal error during sync: $e');
      errors.add('Fatal: $e');
    } finally {
      _isSyncing = false;
      _isSyncingController.add(false);
    }

    return SyncResult(
      tripsSynced: tripsSynced,
      logsSynced: logsSynced,
      errors: errors,
    );
  }

  /// Check if error is a network error
  bool _isNetworkError(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
  }

  /// Clean up resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _isSyncingController.close();
    _isInitialized = false;
    print('🔒 SyncService disposed');
  }
}

/// Result of a sync operation
class SyncResult {
  final int tripsSynced;
  final int logsSynced;
  final List<String> errors;

  SyncResult({
    required this.tripsSynced,
    required this.logsSynced,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get isSuccess => !hasErrors && (tripsSynced > 0 || logsSynced > 0);

  String get message {
    if (hasErrors) {
      return 'Đồng bộ thất bại: ${errors.first}';
    }
    if (tripsSynced == 0 && logsSynced == 0) {
      return 'Không có dữ liệu cần đồng bộ';
    }
    return 'Đã đồng bộ: $tripsSynced chuyến, $logsSynced nhật ký';
  }
}

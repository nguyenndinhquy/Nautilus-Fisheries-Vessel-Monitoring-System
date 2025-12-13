import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import '../../data/models/fishing_log_model.dart';
import '../../data/repositories/fishing_log_repository.dart';

/// States for fishing log management
abstract class FishingLogState {}

class FishingLogInitial extends FishingLogState {}

class FishingLogLoading extends FishingLogState {}

class FishingLogLoaded extends FishingLogState {
  final List<FishingLogModel> logs;
  final int unsyncedCount;

  FishingLogLoaded(this.logs)
    : unsyncedCount = logs.where((log) => !log.isSynced).length;
}

class FishingLogOperationSuccess extends FishingLogState {
  final String message;
  FishingLogOperationSuccess(this.message);
}

class FishingLogError extends FishingLogState {
  final String message;
  FishingLogError(this.message);
}

/// Cubit for managing fishing log operations
class FishingLogCubit extends Cubit<FishingLogState> {
  final FishingLogRepository repository;
  String? _currentTripId;

  FishingLogCubit({required this.repository}) : super(FishingLogInitial());

  /// Load fishing logs for a trip
  Future<void> loadLogs(String tripId) async {
    _currentTripId = tripId;
    emit(FishingLogLoading());

    try {
      print('📋 Loading fishing logs for trip: $tripId');
      final logs = await repository.getLogs(tripId);

      print('✅ Loaded ${logs.length} logs');
      emit(FishingLogLoaded(logs));
    } catch (e) {
      print('❌ Error loading logs: $e');
      emit(FishingLogError('Lỗi khi tải nhật ký: $e'));
    }
  }

  /// Add new fishing log
  Future<void> addLog(FishingLogModel log, File? photoFile) async {
    try {
      print('🆕 Adding fishing log...');

      final result = await repository.createLog(log: log, photoFile: photoFile);

      if (result['success'] == true) {
        emit(FishingLogOperationSuccess(result['message'] ?? 'Đã lưu nhật ký'));

        // Reload logs
        if (_currentTripId != null) {
          await loadLogs(_currentTripId!);
        }
      } else {
        emit(FishingLogError(result['message'] ?? 'Lỗi khi lưu'));
      }
    } catch (e) {
      print('❌ Error adding log: $e');
      emit(FishingLogError('Lỗi khi thêm nhật ký: $e'));
    }
  }

  /// Sync all unsynced logs
  Future<void> syncLogs() async {
    try {
      print('🔄 Syncing logs...');
      await repository.syncUnsyncedLogs();

      // Reload to show updated sync status
      if (_currentTripId != null) {
        await loadLogs(_currentTripId!);
      }

      emit(FishingLogOperationSuccess('Đã đồng bộ'));
    } catch (e) {
      print('❌ Error syncing: $e');
      emit(FishingLogError('Lỗi khi đồng bộ: $e'));
    }
  }
}

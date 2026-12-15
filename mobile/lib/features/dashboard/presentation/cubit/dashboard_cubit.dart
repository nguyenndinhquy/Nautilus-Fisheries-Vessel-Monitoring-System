import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/dashboard_stats_model.dart';
import '../../data/repositories/dashboard_repository.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;
  DashboardStatsModel? _currentStats;

  DashboardCubit({required this.repository}) : super(DashboardInitial());

  /// Load dashboard statistics for a vessel
  ///
  /// Calls GET /api/dashboard?vesselId={id}
  /// Backend returns: totalTrips, currentTrip, totalCatchWeight,
  /// pendingNotifications, expiringDocuments
  Future<void> loadDashboardStats(String vesselId) async {
    emit(DashboardLoading());

    try {
      // Use real API endpoint (now available in backend)
      final stats = await repository.getDashboardStats(vesselId);

      if (isClosed) return;

      _currentStats = stats;
      emit(DashboardLoaded(stats: stats));
    } catch (e) {
      if (isClosed) return;
      emit(DashboardError(message: 'Lỗi khi tải dữ liệu dashboard: $e'));
    }
  }

  /// Refresh dashboard statistics
  Future<void> refreshStats(String vesselId) async {
    await loadDashboardStats(vesselId);
  }

  /// Get current stats
  DashboardStatsModel? get currentStats => _currentStats;
}

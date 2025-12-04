import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/dashboard_stats_model.dart';
import '../../data/repositories/dashboard_repository.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;
  DashboardStatsModel? _currentStats;

  DashboardCubit({required this.repository}) : super(DashboardInitial());

  /// Load dashboard statistics
  Future<void> loadDashboardStats(
    String vesselId,
    String userId, {
    bool useMock = true,
  }) async {
    emit(DashboardLoading());
    try {
      final stats = useMock
          ? await repository.getMockDashboardStats(vesselId, userId)
          : await repository.getDashboardStats(vesselId, userId);

      if (isClosed) return;

      _currentStats = stats;
      emit(DashboardLoaded(stats: stats));
    } catch (e) {
      if (isClosed) return;
      emit(DashboardError(message: e.toString()));
    }
  }

  /// Refresh dashboard statistics
  Future<void> refreshStats(
    String vesselId,
    String userId, {
    bool useMock = true,
  }) async {
    await loadDashboardStats(vesselId, userId, useMock: useMock);
  }

  /// Get current stats
  DashboardStatsModel? get currentStats => _currentStats;
}

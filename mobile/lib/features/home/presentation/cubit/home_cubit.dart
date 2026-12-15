import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../vessel_manage/data/models/vessel_model.dart';
import '../../../vessel_manage/data/repositories/vessel_repository.dart';
import '../../../../core/services/vessel_selection_service.dart';

/// States for home page vessel auto-selection
abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

/// User has exactly 1 vessel - auto-selected
class VesselAutoSelected extends HomeState {
  final VesselModel vessel;
  VesselAutoSelected(this.vessel);
}

/// User has multiple vessels - requires selection
class VesselSelectionRequired extends HomeState {
  final List<VesselModel> vessels;
  VesselSelectionRequired(this.vessels);
}

/// User has no vessels assigned
class NoVesselsAssigned extends HomeState {}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

/// Cubit for managing vessel auto-selection on homepage
class HomeCubit extends Cubit<HomeState> {
  final VesselRepository repository;

  HomeCubit({required this.repository}) : super(HomeInitial());

  /// Check and auto-select vessel on homepage init
  Future<void> checkVesselAutoSelection() async {
    emit(HomeLoading());

    try {
      print('Checking vessel auto-selection');
      final cachedVesselId = await VesselSelectionService.getSelectedVesselId();

      final vessels = await repository.getMyVessels();

      // ✅ FIX: Validate cached vessel still exists and user still has access
      if (cachedVesselId != null && cachedVesselId.isNotEmpty) {
        final cachedVesselValid = vessels.any((v) => v.id == cachedVesselId);

        if (!cachedVesselValid) {
          print('⚠️ Cached vessel no longer accessible, clearing cache');
          await VesselSelectionService.clearSelectedVessel();
          // Fall through to re-selection below
        } else {
          // ✅ FIX: Emit VesselAutoSelected instead of HomeInitial
          // This ensures dashboard loads correctly on first login
          final cachedVessel = vessels.firstWhere(
            (v) => v.id == cachedVesselId,
          );
          print('✅ Using cached vessel: ${cachedVessel.name}');
          if (!isClosed) emit(VesselAutoSelected(cachedVessel));
          return;
        }
      }

      // No vessels assigned
      if (vessels.isEmpty) {
        print('No vessels assigned to user');
        if (!isClosed) emit(NoVesselsAssigned());
        return;
      }

      // Auto-select if only one vessel
      if (vessels.length == 1) {
        final vessel = vessels.first;
        print('Auto-selecting single vessel: ${vessel.name}');

        await VesselSelectionService.setSelectedVessel(
          vesselId: vessel.id,
          vesselName: vessel.name,
        );

        if (!isClosed) emit(VesselAutoSelected(vessel));
        return;
      }

      // Multiple vessels - require user selection
      print('User has ${vessels.length} vessels - selection required');
      if (!isClosed) emit(VesselSelectionRequired(vessels));
    } catch (e) {
      print('Error during vessel auto-selection: $e');
      if (!isClosed) emit(HomeError('Lỗi khi tải danh sách tàu: $e'));
    }
  }

  /// Manually select a vessel from list
  Future<void> selectVessel(VesselModel vessel) async {
    try {
      await VesselSelectionService.setSelectedVessel(
        vesselId: vessel.id,
        vesselName: vessel.name,
      );

      if (!isClosed) emit(VesselAutoSelected(vessel));
    } catch (e) {
      if (!isClosed) emit(HomeError('Lỗi khi chọn tàu: $e'));
    }
  }

  /// Get currently selected vessel ID from state
  String? get selectedVesselId {
    final currentState = state;
    if (currentState is VesselAutoSelected) {
      return currentState.vessel.id;
    }
    return null;
  }
}

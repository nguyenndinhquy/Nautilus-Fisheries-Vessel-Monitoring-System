import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/vessel_repository.dart';
import 'vessel_overview_state.dart';

class VesselOverviewCubit extends Cubit<VesselOverviewState> {
  final VesselRepository repository;

  VesselOverviewCubit({required this.repository}) : super(VesselOverviewInitial());

  Future<void> loadOverview(String vesselId, {bool useMock = false}) async {
    emit(VesselOverviewLoading());
    try {
      final overview = useMock
          ? await repository.getMockVesselOverview(vesselId)
          : await repository.getVesselOverview(vesselId);
      emit(VesselOverviewLoaded(overview: overview));
    } catch (e) {
      emit(VesselOverviewError(message: e.toString()));
    }
  }
}

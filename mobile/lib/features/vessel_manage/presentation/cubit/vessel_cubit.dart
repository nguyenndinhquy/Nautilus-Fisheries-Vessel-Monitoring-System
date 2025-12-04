import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/vessel_repository.dart';
import 'vessel_state.dart';

class VesselCubit extends Cubit<VesselState> {
  final VesselRepository repository;

  VesselCubit({required this.repository}) : super(VesselInitial());

  Future<void> loadVesselInfo(String vesselId, {bool useMock = false}) async {
    emit(VesselLoading());
    try {
      final vessel = useMock
          ? await repository.getMockVesselDetails(vesselId)
          : await repository.getVesselDetails(vesselId);
      emit(VesselLoaded(vessel: vessel));
    } catch (e) {
      emit(VesselError(message: e.toString()));
    }
  }
}

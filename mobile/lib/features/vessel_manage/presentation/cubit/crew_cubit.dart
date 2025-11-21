import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/crew_repository.dart';
import '../../data/models/crew_member_model.dart';
import 'crew_state.dart';

class CrewCubit extends Cubit<CrewState> {
  final CrewRepository repository;
  List<CrewMemberModel> _crewMembers = [];

  CrewCubit({required this.repository}) : super(CrewInitial());

  Future<void> loadCrewMembers(String vesselId, {bool useMock = true}) async {
    emit(CrewLoading());
    try {
      _crewMembers = useMock
          ? await repository.getMockCrewMembers(vesselId)
          : await repository.getCrewMembers(vesselId);
      emit(CrewLoaded(crewMembers: _crewMembers));
    } catch (e) {
      emit(CrewError(message: e.toString()));
    }
  }

  Future<void> addCrewMember(
    String vesselId,
    CrewMemberModel member, {
    bool useMock = true,
  }) async {
    emit(CrewAdding());
    try {
      final addedMember = useMock
          ? await repository.mockAddCrewMember(vesselId, member)
          : await repository.addCrewMember(vesselId, member);
      
      // Add to local list
      _crewMembers = [..._crewMembers, addedMember];
      
      emit(CrewAdded(addedMember: addedMember));
      // Return to loaded state with updated list
      emit(CrewLoaded(crewMembers: _crewMembers));
    } catch (e) {
      emit(CrewError(message: e.toString()));
      // Return to loaded state with existing list
      if (_crewMembers.isNotEmpty) {
        emit(CrewLoaded(crewMembers: _crewMembers));
      }
    }
  }
}

import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/crew_repository.dart';
import '../../data/models/crew_member_model.dart';
import 'crew_state.dart';

class CrewCubit extends Cubit<CrewState> {
  final CrewRepository repository;
  List<CrewMemberModel> _crewMembers = [];

  CrewCubit({required this.repository}) : super(CrewInitial());

  Future<void> loadCrewMembers(String vesselId, {bool useMock = false}) async {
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
    bool useMock = false,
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

  /// Upload a photo and return the URL
  Future<String?> uploadPhoto(File photoFile) async {
    emit(CrewPhotoUploading());
    try {
      final photoUrl = await repository.uploadPhoto(photoFile);
      emit(CrewPhotoUploaded(photoUrl: photoUrl));
      return photoUrl;
    } catch (e) {
      emit(CrewPhotoUploadError(message: e.toString()));
      return null;
    }
  }

  /// Add crew member with photo upload
  Future<void> addCrewMemberWithPhoto(
    String vesselId,
    CrewMemberModel member,
    File? photoFile, {
    bool useMock = false,
  }) async {
    try {
      String? photoUrl;

      // Step 1: Upload photo if provided
      if (photoFile != null && !useMock) {
        emit(CrewPhotoUploading());
        photoUrl = await repository.uploadPhoto(photoFile);
      }

      // Step 2: Create crew member with photo URL
      emit(CrewAdding());
      final memberWithPhoto = CrewMemberModel(
        id: member.id,
        name: member.name,
        position: member.position,
        phone: member.phone,
        email: member.email,
        emergencyContact: member.emergencyContact,
        photoUrl: photoUrl,
      );

      final addedMember = useMock
          ? await repository.mockAddCrewMember(vesselId, memberWithPhoto)
          : await repository.addCrewMember(vesselId, memberWithPhoto);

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

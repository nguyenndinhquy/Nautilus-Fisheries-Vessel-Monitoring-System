import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/crew_repository.dart';
import '../../data/models/crew_member_model.dart';
import '../../../auth/data/models/user_model.dart';
import 'crew_state.dart';

class CrewCubit extends Cubit<CrewState> {
  final CrewRepository repository;
  List<CrewMemberModel> _crewMembers = [];
  UserModel? _assignedCaptain;

  CrewCubit({required this.repository}) : super(CrewInitial());

  /// Load crew data including assigned captain and crew members
  Future<void> loadCrewData(String vesselId, {bool useMock = false}) async {
    emit(CrewLoading());
    try {
      // Gọi song song 2 API để lấy captain và crew list
      final results = await Future.wait([
        _loadAssignedCaptain(vesselId, useMock: useMock),
        _loadCrewList(vesselId, useMock: useMock),
      ]);

      _assignedCaptain = results[0] as UserModel?;
      _crewMembers = results[1] as List<CrewMemberModel>;

      emit(
        CrewLoaded(
          crewMembers: _crewMembers,
          assignedCaptain: _assignedCaptain,
        ),
      );
    } catch (e) {
      emit(CrewError(message: e.toString()));
    }
  }

  /// Load assigned captain (private helper)
  Future<UserModel?> _loadAssignedCaptain(
    String vesselId, {
    bool useMock = false,
  }) async {
    if (useMock) return null; // Mock mode doesn't have captain assignment

    try {
      final captainData = await repository.getAssignedCaptain(vesselId);
      if (captainData != null) {
        return UserModel.fromJson(captainData);
      }
      return null;
    } catch (e) {
      // Return null if captain not found or endpoint doesn't exist
      return null;
    }
  }

  /// Load crew list (private helper)
  Future<List<CrewMemberModel>> _loadCrewList(
    String vesselId, {
    bool useMock = false,
  }) async {
    return useMock
        ? await repository.getMockCrewMembers(vesselId)
        : await repository.getCrewMembers(vesselId);
  }

  /// Legacy method for backward compatibility
  Future<void> loadCrewMembers(String vesselId, {bool useMock = false}) async {
    await loadCrewData(vesselId, useMock: useMock);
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
      emit(
        CrewLoaded(
          crewMembers: _crewMembers,
          assignedCaptain: _assignedCaptain,
        ),
      );
    } catch (e) {
      emit(CrewError(message: e.toString()));
      // Return to loaded state with existing list
      if (_crewMembers.isNotEmpty) {
        emit(
          CrewLoaded(
            crewMembers: _crewMembers,
            assignedCaptain: _assignedCaptain,
          ),
        );
      }
    }
  }

  /// Delete a crew member
  Future<void> deleteCrewMember(String crewId, {bool useMock = false}) async {
    emit(CrewDeleting());
    try {
      if (!useMock) {
        await repository.deleteCrewMember(crewId);
      }

      // Remove from local list
      _crewMembers = _crewMembers.where((m) => m.id != crewId).toList();

      emit(CrewDeleted(deletedMemberId: crewId));
      // Return to loaded state with updated list
      emit(
        CrewLoaded(
          crewMembers: _crewMembers,
          assignedCaptain: _assignedCaptain,
        ),
      );
    } catch (e) {
      emit(CrewError(message: e.toString()));
      // Return to loaded state with existing list
      if (_crewMembers.isNotEmpty) {
        emit(
          CrewLoaded(
            crewMembers: _crewMembers,
            assignedCaptain: _assignedCaptain,
          ),
        );
      }
    }
  }

  /// Update an existing crew member
  Future<void> updateCrewMember({
    required String vesselId,
    required String crewId,
    required CrewMemberModel updatedMember,
    File? photoFile,
    bool useMock = false,
  }) async {
    emit(CrewUpdating());
    try {
      final updated = useMock
          ? updatedMember // Mock mode: just use the provided member
          : await repository.updateCrewMember(
              vesselId: vesselId,
              crewId: crewId,
              member: updatedMember,
              photoFile: photoFile,
            );

      // Update in local list
      final index = _crewMembers.indexWhere((m) => m.id == crewId);
      if (index != -1) {
        _crewMembers = [
          ..._crewMembers.sublist(0, index),
          updated,
          ..._crewMembers.sublist(index + 1),
        ];
      }

      // Reload from server to get latest data and trigger UI update
      await loadCrewData(vesselId);
    } catch (e) {
      emit(CrewError(message: e.toString()));
      // Return to loaded state with existing list
      if (_crewMembers.isNotEmpty) {
        emit(
          CrewLoaded(
            crewMembers: _crewMembers,
            assignedCaptain: _assignedCaptain,
          ),
        );
      }
    }
  }

  /// Assign a crew member as the managing captain
  Future<void> assignCaptain({
    required String vesselId,
    required String crewMemberId,
    bool useMock = false,
  }) async {
    emit(CaptainAssigning());
    try {
      if (!useMock) {
        await repository.assignCaptain(
          vesselId: vesselId,
          crewMemberId: crewMemberId,
        );
      }

      emit(const CaptainAssigned());
      // Reload crew data to get updated captain info
      await loadCrewData(vesselId);
    } catch (e) {
      emit(CrewError(message: e.toString()));
      // Return to loaded state with existing data
      if (_crewMembers.isNotEmpty) {
        emit(
          CrewLoaded(
            crewMembers: _crewMembers,
            assignedCaptain: _assignedCaptain,
          ),
        );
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
        role: member.role, // Include role
      );

      final addedMember = useMock
          ? await repository.mockAddCrewMember(vesselId, memberWithPhoto)
          : await repository.addCrewMember(vesselId, memberWithPhoto);

      // Add to local list
      _crewMembers = [..._crewMembers, addedMember];

      emit(CrewAdded(addedMember: addedMember));
      // Return to loaded state with updated list
      emit(
        CrewLoaded(
          crewMembers: _crewMembers,
          assignedCaptain: _assignedCaptain,
        ),
      );
    } catch (e) {
      emit(CrewError(message: e.toString()));
      // Return to loaded state with existing list
      if (_crewMembers.isNotEmpty) {
        emit(
          CrewLoaded(
            crewMembers: _crewMembers,
            assignedCaptain: _assignedCaptain,
          ),
        );
      }
    }
  }
}

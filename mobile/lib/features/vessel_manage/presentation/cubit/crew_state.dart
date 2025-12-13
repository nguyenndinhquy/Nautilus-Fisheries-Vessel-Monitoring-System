import 'package:equatable/equatable.dart';
import '../../data/models/crew_member_model.dart';
import '../../../auth/data/models/user_model.dart';

abstract class CrewState extends Equatable {
  const CrewState();

  @override
  List<Object?> get props => [];
}

class CrewInitial extends CrewState {}

class CrewLoading extends CrewState {}

class CrewLoaded extends CrewState {
  final List<CrewMemberModel> crewMembers;
  final UserModel? assignedCaptain; // Thuyền trưởng quản lý (User Account)

  const CrewLoaded({required this.crewMembers, this.assignedCaptain});

  @override
  List<Object?> get props => [crewMembers, assignedCaptain];
}

class CrewError extends CrewState {
  final String message;

  const CrewError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CrewAdding extends CrewState {}

class CrewAdded extends CrewState {
  final CrewMemberModel addedMember;

  const CrewAdded({required this.addedMember});

  @override
  List<Object?> get props => [addedMember];
}

class CrewPhotoUploading extends CrewState {}

class CrewPhotoUploaded extends CrewState {
  final String photoUrl;

  const CrewPhotoUploaded({required this.photoUrl});

  @override
  List<Object?> get props => [photoUrl];
}

class CrewPhotoUploadError extends CrewState {
  final String message;

  const CrewPhotoUploadError({required this.message});

  @override
  List<Object?> get props => [message];
}

// Delete states
class CrewDeleting extends CrewState {}

class CrewDeleted extends CrewState {
  final String deletedMemberId;

  const CrewDeleted({required this.deletedMemberId});

  @override
  List<Object?> get props => [deletedMemberId];
}

// Update states
class CrewUpdating extends CrewState {}

class CrewUpdated extends CrewState {
  final CrewMemberModel updatedMember;

  const CrewUpdated({required this.updatedMember});

  @override
  List<Object?> get props => [updatedMember];
}

// Captain assignment states
class CaptainAssigning extends CrewState {}

class CaptainAssigned extends CrewState {
  const CaptainAssigned();

  @override
  List<Object?> get props => [];
}

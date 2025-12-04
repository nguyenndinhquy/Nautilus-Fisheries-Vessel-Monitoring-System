import 'package:equatable/equatable.dart';
import '../../data/models/crew_member_model.dart';

abstract class CrewState extends Equatable {
  const CrewState();

  @override
  List<Object?> get props => [];
}

class CrewInitial extends CrewState {}

class CrewLoading extends CrewState {}

class CrewLoaded extends CrewState {
  final List<CrewMemberModel> crewMembers;

  const CrewLoaded({required this.crewMembers});

  @override
  List<Object?> get props => [crewMembers];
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

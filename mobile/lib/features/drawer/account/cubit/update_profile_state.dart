import 'package:equatable/equatable.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';

abstract class UpdateProfileState extends Equatable {
  const UpdateProfileState();

  @override
  List<Object> get props => [];
}

class UpdateProfileInitial extends UpdateProfileState {}

class UpdateProfileLoading extends UpdateProfileState {}

class UpdateProfileSuccess extends UpdateProfileState {
  final UserModel user;

  const UpdateProfileSuccess({required this.user});

  @override
  List<Object> get props => [user];
}

class UpdateProfileFailure extends UpdateProfileState {
  final String error;

  const UpdateProfileFailure({required this.error});

  @override
  List<Object> get props => [error];
}

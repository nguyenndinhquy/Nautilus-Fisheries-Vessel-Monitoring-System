import 'package:equatable/equatable.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';

abstract class SigninState extends Equatable {
  const SigninState();

  @override
  List<Object> get props => [];
}

class SigninInitial extends SigninState {}

class SigninLoading extends SigninState {}

// ...

class SigninSuccess extends SigninState {
  final UserModel? user;

  const SigninSuccess({this.user});

  @override
  List<Object> get props => [if (user != null) user!];
}

class SigninFailure extends SigninState {
  final String error;

  const SigninFailure({required this.error});

  @override
  List<Object> get props => [error];
}

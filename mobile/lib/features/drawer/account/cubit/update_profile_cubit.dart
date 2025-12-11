import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/account_repository.dart';
import 'update_profile_state.dart';

class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  final AccountRepository _repository;

  UpdateProfileCubit({required AccountRepository repository})
    : _repository = repository,
      super(UpdateProfileInitial());

  Future<void> updateProfile({
    String? username,
    String? email,
    String? phone,
  }) async {
    emit(UpdateProfileLoading());

    try {
      final updatedUser = await _repository.updateProfile(
        username: username,
        email: email,
        phone: phone,
      );
      emit(UpdateProfileSuccess(user: updatedUser));
    } catch (e) {
      emit(
        UpdateProfileFailure(error: e.toString().replaceAll('Exception: ', '')),
      );
    }
  }
}

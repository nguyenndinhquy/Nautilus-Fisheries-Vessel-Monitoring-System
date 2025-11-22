import 'package:flutter_bloc/flutter_bloc.dart';
import 'update_profile_state.dart';

class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  UpdateProfileCubit() : super(UpdateProfileInitial());

  Future<void> updateProfile(String name, String email) async {
    emit(UpdateProfileLoading());
    try {
      // Simulate network request
      await Future.delayed(const Duration(seconds: 1));
      
      // In a real app, you would make an API call here.
      // For now, we'll just assume it's successful.
      print('Simulating profile update for $name, $email');

      emit(UpdateProfileSuccess());
    } catch (e) {
      emit(UpdateProfileFailure(error: e.toString()));
    }
  }
}

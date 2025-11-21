
import 'package:flutter_bloc/flutter_bloc.dart';
import 'change_password_state.dart';

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit() : super(ChangePasswordInitial());

  Future<void> changePassword(String oldPassword, String newPassword, String confirmPassword) async {
    emit(ChangePasswordLoading());
    try {
      if (newPassword != confirmPassword) {
        emit(const ChangePasswordFailure(error: 'New passwords do not match!'));
        return;
      }
      
      // Simulate network request
      await Future.delayed(const Duration(seconds: 1));
      
      // In a real app, you would make an API call here.
      print('Simulating change password');

      emit(ChangePasswordSuccess());
    } catch (e) {
      emit(ChangePasswordFailure(error: e.toString()));
    }
  }
}

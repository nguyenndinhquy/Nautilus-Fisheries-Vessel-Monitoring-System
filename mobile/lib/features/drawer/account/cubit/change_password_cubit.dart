import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/account_repository.dart';
import 'change_password_state.dart';

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  final AccountRepository _repository;

  ChangePasswordCubit({required AccountRepository repository})
    : _repository = repository,
      super(ChangePasswordInitial());

  Future<void> changePassword(
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    emit(ChangePasswordLoading());

    try {
      // Client-side validation
      if (newPassword != confirmPassword) {
        emit(
          const ChangePasswordFailure(error: 'Mật khẩu xác nhận không khớp'),
        );
        return;
      }

      if (newPassword.length < 6) {
        emit(
          const ChangePasswordFailure(
            error: 'Mật khẩu phải có ít nhất 6 ký tự',
          ),
        );
        return;
      }

      // Call API
      await _repository.changePassword(
        currentPassword: oldPassword,
        newPassword: newPassword,
      );

      emit(ChangePasswordSuccess());
    } catch (e) {
      emit(
        ChangePasswordFailure(
          error: e.toString().replaceAll('Exception: ', ''),
        ),
      );
    }
  }
}

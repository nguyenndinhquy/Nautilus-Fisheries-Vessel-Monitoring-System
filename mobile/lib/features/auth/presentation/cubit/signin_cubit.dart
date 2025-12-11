import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:quanlytauca/features/auth/data/repositories/auth_repository.dart';
import 'signin_state.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';

class SigninCubit extends Cubit<SigninState> {
  final AuthRepository authRepository;

  SigninCubit({required this.authRepository}) : super(SigninInitial());

  Future<void> signIn(String username, String password) async {
    emit(SigninLoading());
    String? lastError;

    for (int i = 0; i < 3; i++) {
      try {
        final result = await authRepository
            .signIn(username, password)
            .timeout(const Duration(seconds: 5));

        // New response format: { 'success': bool, 'user': UserModel?, 'message': String }
        final success = result['success'] as bool;
        final user = result['user'] as UserModel?;
        final message = result['message'] as String;

        if (success) {
          emit(SigninSuccess(user: user));
          return; // Success, exit function
        } else {
          lastError = 'Đăng nhập thất bại: $message';
          emit(SigninFailure(error: lastError));
          return;
        }
      } on TimeoutException catch (_) {
        lastError = 'Không thể đăng nhập lúc này. Vui lòng thử lại sau.';
        // Continue to next iteration
      } catch (e) {
        lastError = e.toString();
        // Continue to next iteration
      }
    }

    // If loop finishes without success
    emit(SigninFailure(error: lastError ?? 'Không thể đăng nhập lúc này.'));
  }

  Future<void> signOut() async {
    try {
      await authRepository.signOut();
      emit(SigninInitial());
    } catch (e) {
      // Even on error, reset to initial state
      emit(SigninInitial());
    }
  }

  /// Update user data after profile changes
  void updateUser(UserModel updatedUser) {
    if (state is SigninSuccess) {
      emit(SigninSuccess(user: updatedUser));
    }
  }
}

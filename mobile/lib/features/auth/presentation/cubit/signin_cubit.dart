import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quanlytauca/features/auth/data/repositories/auth_repository.dart';
import 'signin_state.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';
import 'package:http/http.dart' as http;


class SigninCubit extends Cubit<SigninState> {
  final AuthRepository authRepository;

  SigninCubit({required this.authRepository}) : super(SigninInitial());

  Future<void> signIn(String username, String password) async {
    emit(SigninLoading());
    try {
      final result = await authRepository.signIn(username, password);
      final response = result['response'] as http.Response;
      final user = result['user'] as UserModel?;

      if (response.statusCode == 200) {
        emit(SigninSuccess(user: user));
      } else {
        emit(SigninFailure(error: 'Đăng nhập thất bại: ${response.body}'));
      }
    } catch (e) {
      emit(SigninFailure(error: e.toString()));
    }
  }

  Future<void> signOut() async {
    try {
      await authRepository.signOut();
      emit(SigninInitial());
    } catch (e) {
      // Handle error if needed
    }
  }
}

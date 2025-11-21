import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quanlytauca/features/auth/data/repositories/auth_repository.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/forget_password_state.dart';
import 'package:http/http.dart' as http;

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  final AuthRepository authRepository;

  ForgetPasswordCubit({required this.authRepository}) : super(ForgetPasswordInitial());

  Future<void> sendRequest(String email) async {
    emit(ForgetPasswordLoading());
    try {
      final http.Response response = await authRepository.forgetPassword(email);
      if (response.statusCode == 200) {
        emit(ForgetPasswordSuccess());
      } else {
        emit(ForgetPasswordFailure(error: 'Gửi yêu cầu thất bại: ${response.body}'));
      }
    } catch (e) {
      emit(ForgetPasswordFailure(error: e.toString()));
    }
  }
}

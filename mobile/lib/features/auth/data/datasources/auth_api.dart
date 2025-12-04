import 'package:dio/dio.dart';
import 'package:quanlytauca/core/network/dio_client.dart';

/// API datasource for authentication operations
class AuthApi {
  final Dio _dio = DioClient().dio;

  /// Login with username and password
  /// Returns Response with data: { status: 'success', data: { accessToken, refreshToken, user } }
  Future<Response> signIn(String username, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );
      return response;
    } on DioException catch (e) {
      print('❌ Login API error: ${e.message}');
      rethrow;
    }
  }

  /// Logout (requires Authorization header - automatically added by interceptor)
  Future<Response> logout() async {
    try {
      final response = await _dio.post('/auth/logout');
      return response;
    } on DioException catch (e) {
      print('❌ Logout API error: ${e.message}');
      rethrow;
    }
  }

  /// Forgot password
  Future<Response> forgetPassword(String email) async {
    try {
      final response = await _dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      return response;
    } on DioException catch (e) {
      print('❌ Forgot password API error: ${e.message}');
      rethrow;
    }
  }
}


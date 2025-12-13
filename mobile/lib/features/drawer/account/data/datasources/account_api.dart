import 'package:dio/dio.dart';

/// API datasource for account operations
class AccountApi {
  final Dio _dio;

  AccountApi({required Dio dio}) : _dio = dio;

  /// Get current user profile
  /// Returns Response with data: { status: 'success', data: { user } }
  Future<Response> getProfile() async {
    try {
      final response = await _dio.get('/auth/me');
      return response;
    } on DioException catch (e) {
      print('❌ Get Profile API error: ${e.message}');
      rethrow;
    }
  }

  /// Update user profile
  /// Returns Response with data: { status: 'success', data: { user } }
  Future<Response> updateProfile({
    String? username,
    String? email,
    String? phone,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (username != null) body['username'] = username;
      if (email != null) body['email'] = email;
      if (phone != null) body['phone'] = phone;

      final response = await _dio.patch('/users/me', data: body);
      return response;
    } on DioException catch (e) {
      print('❌ Update Profile API error: ${e.message}');
      rethrow;
    }
  }

  /// Change password
  /// Returns Response with data: { status: 'success', message: '...' }
  /// Note: After successful password change, refresh token is invalidated
  Future<Response> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      return response;
    } on DioException catch (e) {
      print('❌ Change Password API error: ${e.message}');
      rethrow;
    }
  }
}

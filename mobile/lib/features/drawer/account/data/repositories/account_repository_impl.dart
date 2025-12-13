import 'package:dio/dio.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';
import '../datasources/account_api.dart';
import 'account_repository.dart';

/// Implementation of AccountRepository
class AccountRepositoryImpl implements AccountRepository {
  final AccountApi _api;

  AccountRepositoryImpl({required AccountApi api}) : _api = api;

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await _api.getProfile();
      final userData = response.data['data'];
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw _handleError(e, 'Không thể lấy thông tin tài khoản');
    } catch (e) {
      throw Exception('Lỗi không xác định: $e');
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? username,
    String? email,
    String? phone,
  }) async {
    try {
      final response = await _api.updateProfile(
        username: username,
        email: email,
        phone: phone,
      );
      final userData = response.data['data'];
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw _handleError(e, 'Không thể cập nhật thông tin');
    } catch (e) {
      throw Exception('Lỗi không xác định: $e');
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _api.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } on DioException catch (e) {
      throw _handleError(e, 'Không thể đổi mật khẩu');
    } catch (e) {
      throw Exception('Lỗi không xác định: $e');
    }
  }

  /// Handle DioException and return user-friendly error message
  Exception _handleError(DioException e, String defaultMessage) {
    if (e.response != null) {
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;

      // Handle specific error responses
      if (data != null && data is Map<String, dynamic>) {
        final message = data['message'] as String?;

        // Handle validation errors
        if (statusCode == 400 && data['errors'] != null) {
          final errors = data['errors'] as List;
          if (errors.isNotEmpty) {
            final firstError = errors.first as Map<String, dynamic>;
            return Exception(firstError['message'] ?? defaultMessage);
          }
        }

        // Return backend error message if available
        if (message != null) {
          return Exception(message);
        }
      }

      // Handle common HTTP status codes
      switch (statusCode) {
        case 401:
          return Exception('Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại');
        case 403:
          return Exception('Bạn không có quyền thực hiện thao tác này');
        case 404:
          return Exception('Không tìm thấy tài nguyên');
        case 500:
          return Exception('Lỗi server. Vui lòng thử lại sau');
        default:
          return Exception(defaultMessage);
      }
    }

    // Network errors
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('Kết nối bị gián đoạn. Vui lòng kiểm tra mạng');
    }

    return Exception(defaultMessage);
  }
}

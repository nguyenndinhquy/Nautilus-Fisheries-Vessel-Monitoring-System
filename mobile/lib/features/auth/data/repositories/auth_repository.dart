import 'package:dio/dio.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';
import 'package:quanlytauca/features/auth/data/datasources/auth_api.dart';
import 'package:quanlytauca/core/services/token_service.dart';
import 'package:quanlytauca/core/services/vessel_selection_service.dart';

/// Repository for authentication operations
class AuthRepository {
  final AuthApi _authApi;
  final TokenService _tokenService;

  AuthRepository({required AuthApi authApi, required TokenService tokenService})
    : _authApi = authApi,
      _tokenService = tokenService;

  /// Sign in with username and password
  /// Returns a map with 'success' (bool), 'user' (UserModel?), and 'message' (String)
  Future<Map<String, dynamic>> signIn(String username, String password) async {
    try {
      final response = await _authApi.signIn(username, password);

      // Backend returns: { "status": "success", "data": { "accessToken": "...", "refreshToken": "...", "user": {...} } }
      final responseData = response.data['data'];
      final accessToken = responseData['accessToken'];
      final refreshToken = responseData['refreshToken'];

      if (accessToken != null && refreshToken != null) {
        await _tokenService.saveTokens(accessToken, refreshToken);
        print('✅ Login successful, tokens saved');
      } else {
        print('❌ Missing tokens in login response');
        return {
          'success': false,
          'user': null,
          'message': 'Invalid response from server',
        };
      }

      // Parse user data
      final userJson = responseData['user'];
      UserModel? user;
      if (userJson != null) {
        user = UserModel.fromJson(userJson);
      }

      return {'success': true, 'user': user, 'message': 'Login successful'};
    } on DioException catch (e) {
      print('❌ Login error: ${e.message}');
      String errorMessage = 'Login failed';

      if (e.response != null) {
        // Server responded with error
        errorMessage =
            e.response?.data['message'] ??
            'Login failed: ${e.response?.statusCode}';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage =
            'Connection timeout. Please check your internet connection.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Cannot connect to server. Please try again.';
      }

      return {'success': false, 'user': null, 'message': errorMessage};
    } catch (e) {
      print('❌ Unexpected error during login: $e');
      return {
        'success': false,
        'user': null,
        'message': 'An unexpected error occurred',
      };
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await _authApi.logout();
      await _tokenService.clearTokens();
      await VesselSelectionService.clearSelectedVessel();
      print('✅ Logout successful');
    } on DioException catch (e) {
      print('Warning: Logout API error: ${e.message}');
      // Clear tokens and cache anyway even if API call fails
      await _tokenService.clearTokens();
      await VesselSelectionService.clearSelectedVessel();
    } catch (e) {
      print('Error during logout: $e');
      // Clear tokens and cache anyway
      await _tokenService.clearTokens();
      await VesselSelectionService.clearSelectedVessel();
    }
  }

  /// Request password reset
  Future<Response> forgetPassword(String email) {
    return _authApi.forgetPassword(email);
  }
}

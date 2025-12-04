import 'package:dio/dio.dart';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';
import 'package:quanlytauca/features/auth/data/datasources/auth_api.dart';
import 'package:quanlytauca/core/services/token_service.dart';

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
      
      print('📦 Full login response: ${response.data}');
      
      // Backend returns: { "status": "success", "data": { "accessToken": "...", "refreshToken": "...", "user": {...} } }
      // Dio automatically parses JSON, so response.data is already a Map
      final responseData = response.data['data'];
      final accessToken = responseData['accessToken'];
      final refreshToken = responseData['refreshToken'];
      
      print('🔐 Login response - Tokens received');
      print('  Access Token: ${accessToken != null ? "${accessToken.toString().substring(0, 20)}..." : "NULL"}');
      print('  Refresh Token: ${refreshToken != null ? "${refreshToken.toString().substring(0, 20)}..." : "NULL"}');
      
      if (accessToken != null && refreshToken != null) {
        // Save both tokens
        await _tokenService.saveTokens(accessToken, refreshToken);
        print('💾 Tokens saved to secure storage');
        
        // Verify tokens were saved
        final savedAccessToken = await _tokenService.getAccessToken();
        final savedRefreshToken = await _tokenService.getRefreshToken();
        print('✅ Token verification: Access=${savedAccessToken != null ? "SUCCESS" : "FAILED"}, Refresh=${savedRefreshToken != null ? "SUCCESS" : "FAILED"}');
      } else {
        print('❌ Missing tokens in login response!');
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
      
      return {
        'success': true,
        'user': user,
        'message': 'Login successful',
      };
    } on DioException catch (e) {
      print('❌ Login error: ${e.message}');
      String errorMessage = 'Login failed';
      
      if (e.response != null) {
        // Server responded with error
        errorMessage = e.response?.data['message'] ?? 'Login failed: ${e.response?.statusCode}';
      } else if (e.type == DioExceptionType.connectionTimeout || 
                 e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Connection timeout. Please check your internet connection.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Cannot connect to server. Please try again.';
      }
      
      return {
        'success': false,
        'user': null,
        'message': errorMessage,
      };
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
      print('Calling logout API...');
      await _authApi.logout();
      print('Logout API called, clearing tokens');
      await _tokenService.clearTokens();
      print('Tokens cleared');
    } on DioException catch (e) {
      print('⚠️ Logout API error: ${e.message}');
      // Clear tokens anyway even if API call fails
      await _tokenService.clearTokens();
    } catch (e) {
      print('❌ Unexpected error during logout: $e');
      // Clear tokens anyway
      await _tokenService.clearTokens();
    }
  }

  /// Request password reset
  Future<Response> forgetPassword(String email) {
    return _authApi.forgetPassword(email);
  }
}


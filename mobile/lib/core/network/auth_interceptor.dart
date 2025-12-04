import 'package:dio/dio.dart';
import 'package:quanlytauca/core/services/token_service.dart';

/// Interceptor to automatically inject tokens and handle 401 errors with refresh logic
class AuthInterceptor extends Interceptor {
  final TokenService _tokenService = TokenService();
  bool _isRefreshing = false;
  final List<RequestOptions> _requestQueue = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip token injection for login and refresh endpoints
    if (options.path.contains('/auth/login') || 
        options.path.contains('/auth/refresh-token')) {
      return handler.next(options);
    }

    // Get access token and inject it
    final accessToken = await _tokenService.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
      print('🔑 Token injected into request: ${options.path}');
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Check if error is 401 (Unauthorized)
    if (err.response?.statusCode == 401) {
      print('⚠️ 401 Unauthorized detected. Attempting token refresh...');

      // Prevent multiple simultaneous refresh attempts
      if (_isRefreshing) {
        print('🔄 Token refresh already in progress. Queueing request...');
        _requestQueue.add(err.requestOptions);
        return;
      }

      _isRefreshing = true;

      try {
        // Attempt to refresh the token
        final refreshToken = await _tokenService.getRefreshToken();
        
        if (refreshToken == null) {
          print('❌ No refresh token available. User needs to login again.');
          _isRefreshing = false;
          // Clear tokens and let the error propagate
          await _tokenService.clearTokens();
          return handler.next(err);
        }

        // Call refresh token API
        final dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:3000/api'));
        final response = await dio.post(
          '/auth/refresh-token',
          data: {'refreshToken': refreshToken},
        );

        if (response.statusCode == 200) {
          // Parse new tokens
          final data = response.data['data'];
          final newAccessToken = data['accessToken'];
          final newRefreshToken = data['refreshToken'];

          print('✅ Token refresh successful!');
          
          // Save new tokens
          await _tokenService.saveTokens(newAccessToken, newRefreshToken);

          // Retry the original failed request with new token
          err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          
          final retryDio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:3000/api'));
          final retryResponse = await retryDio.fetch(err.requestOptions);
          
          _isRefreshing = false;
          
          // Process queued requests
          _processRequestQueue(newAccessToken);
          
          return handler.resolve(retryResponse);
        } else {
          print('❌ Token refresh failed with status: ${response.statusCode}');
          _isRefreshing = false;
          await _tokenService.clearTokens();
          return handler.next(err);
        }
      } catch (e) {
        print('❌ Token refresh error: $e');
        _isRefreshing = false;
        await _tokenService.clearTokens();
        _requestQueue.clear();
        return handler.next(err);
      }
    }

    // For non-401 errors, just pass them through
    handler.next(err);
  }

  /// Process queued requests after successful token refresh
  void _processRequestQueue(String newAccessToken) async {
    print('📋 Processing ${_requestQueue.length} queued requests...');
    
    for (var options in _requestQueue) {
      try {
        options.headers['Authorization'] = 'Bearer $newAccessToken';
        final dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:3000/api'));
        await dio.fetch(options);
      } catch (e) {
        print('❌ Failed to process queued request: $e');
      }
    }
    
    _requestQueue.clear();
  }
}

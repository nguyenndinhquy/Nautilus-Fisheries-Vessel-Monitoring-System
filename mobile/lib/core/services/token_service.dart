import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service to securely store and retrieve authentication tokens
class TokenService {
  // Singleton pattern
  static final TokenService _instance = TokenService._internal();
  factory TokenService([FlutterSecureStorage? storage]) => _instance;

  TokenService._internal() : _secureStorage = const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  /// Save both access and refresh tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    print('💾 Saving tokens...');
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    print('✅ Tokens saved successfully');
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    // print('🔍 Getting access token: ${token != null ? "${token.substring(0, 20)}..." : "NULL"}');
    return token;
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    final token = await _secureStorage.read(key: _refreshTokenKey);
    // print('🔍 Getting refresh token: ${token != null ? "${token.substring(0, 20)}..." : "NULL"}');
    return token;
  }

  /// Get user role from access token
  Future<String?> getUserRole() async {
    final token = await getAccessToken();
    if (token == null) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(resp);
      return payloadMap['role'];
    } catch (e) {
      print('Error decoding token: $e');
      return null;
    }
  }

  /// Clear all tokens (for logout)
  Future<void> clearTokens() async {
    print('🗑️ Clearing all tokens');
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    print('✅ Tokens cleared');
  }

  // Legacy methods for backward compatibility (deprecated)
  @Deprecated('Use saveTokens instead')
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _accessTokenKey, value: token);
  }

  @Deprecated('Use getAccessToken instead')
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  @Deprecated('Use clearTokens instead')
  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _accessTokenKey);
  }
}

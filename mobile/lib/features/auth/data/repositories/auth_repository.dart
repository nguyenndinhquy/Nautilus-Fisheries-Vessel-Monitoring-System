import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:quanlytauca/features/auth/data/models/user_model.dart';
import 'package:quanlytauca/features/auth/data/datasources/auth_api.dart';
import 'package:quanlytauca/core/services/token_service.dart';

class AuthRepository {
  final AuthApi _authApi;
  final TokenService _tokenService;

  AuthRepository({required AuthApi authApi, required TokenService tokenService})
      : _authApi = authApi,
        _tokenService = tokenService;

  Future<Map<String, dynamic>> signIn(String username, String password) async {
    final response = await _authApi.signIn(username, password);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      if (token != null) {
        await _tokenService.saveToken(token);
      }
      // Assuming the API returns user object inside 'user' key or at root
      // Adjust based on actual API response. 
      // If API returns { token: "...", user: { ... } }
      final userJson = data['user']; 
      UserModel? user;
      if (userJson != null) {
         user = UserModel.fromJson(userJson);
      }
      
      return {
        'response': response,
        'user': user,
      };
    }
    return {
      'response': response,
      'user': null,
    };
  }

  Future<void> signOut() async {
    final token = await _tokenService.getToken();
    if (token != null) {
      print('Calling logout API with token: $token');
      await _authApi.Logout(token);
      print('Logout API called, deleting token');
      await _tokenService.deleteToken();
      print('Token deleted');
    } else {
      print('No token found');
    }
  }

  Future<http.Response> forgetPassword(String email) {
    return _authApi.forgetPassword(email);
  }
}

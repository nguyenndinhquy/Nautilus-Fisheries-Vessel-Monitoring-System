import 'package:dio/dio.dart';
import 'package:quanlytauca/core/config/app_config.dart';
import 'package:quanlytauca/core/network/auth_interceptor.dart';

/// Singleton Dio client for making HTTP requests
class DioClient {
  static final DioClient _instance = DioClient._internal();
  late final Dio _dio;

  factory DioClient() => _instance;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor());

    // Add concise logging interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('→ ${options.method} ${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          print('← ${response.statusCode} ${response.requestOptions.path}');
          handler.next(response);
        },
        onError: (error, handler) {
          print(
            '❌ ${error.requestOptions.method} ${error.requestOptions.path}',
          );
          print('   Error: ${error.message}');
          if (error.response != null) {
            print('   Status: ${error.response?.statusCode}');
          }
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;
}

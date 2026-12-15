import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConfig {
  /// Override at build time, e.g. `flutter run --dart-define=API_URL=http://192.168.1.10:3000`
  static const String _apiUrlOverride = String.fromEnvironment('API_URL');

  /// Backend origin, without the `/api` prefix.
  static String get baseUrl {
    if (_apiUrlOverride.isNotEmpty) {
      return _apiUrlOverride;
    } else if (kIsWeb) {
      return 'http://localhost:3000';
    } else if (Platform.isAndroid) {
      // The Android emulator reaches the host machine through 10.0.2.2
      return 'http://10.0.2.2:3000';
    } else {
      return 'http://localhost:3000';
    }
  }

  /// REST API root.
  static String get apiUrl => '$baseUrl/api';
}

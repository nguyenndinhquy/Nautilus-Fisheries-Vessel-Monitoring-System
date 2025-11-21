import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class WeatherData {
  final String cityName;
  final double temperature;
  final String description;
  final String iconCode;
  final double windSpeed;
  final int humidity;

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.windSpeed,
    required this.humidity,
  });

}

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherData?> getWeather(LatLng location) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?latitude=${location.latitude}&longitude=${location.longitude}&current_weather=true&windspeed_unit=ms',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current_weather'];
        final wmoCode = current['weathercode'] as int;

        return WeatherData(
          cityName: '${location.latitude.toStringAsFixed(2)}, ${location.longitude.toStringAsFixed(2)}', // Open-Meteo doesn't return city name
          temperature: (current['temperature'] as num).toDouble(),
          description: _getWmoDescription(wmoCode),
          iconCode: _getWmoIconCode(wmoCode),
          windSpeed: (current['windspeed'] as num).toDouble(),
          humidity: 0, // Open-Meteo current_weather doesn't include humidity by default, would need hourly/daily
        );
      } else {
        print('Failed to load weather data: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching weather: $e');
      return null;
    }
  }

  String _getWmoDescription(int code) {
    switch (code) {
      case 0: return 'Trời quang';
      case 1: return 'Ít mây';
      case 2: return 'Mây rải rác';
      case 3: return 'Nhiều mây';
      case 45: case 48: return 'Sương mù';
      case 51: case 53: case 55: return 'Mưa phùn';
      case 61: case 63: case 65: return 'Mưa rào';
      case 71: case 73: case 75: return 'Tuyết rơi';
      case 80: case 81: case 82: return 'Mưa lớn';
      case 95: case 96: case 99: return 'Giông bão';
      default: return 'Không xác định';
    }
  }

  // Map WMO codes to OpenWeatherMap icon codes for compatibility with existing UI
  String _getWmoIconCode(int code) {
    switch (code) {
      case 0: return '01d';
      case 1: return '02d';
      case 2: return '03d';
      case 3: return '04d';
      case 45: case 48: return '50d';
      case 51: case 53: case 55: return '09d';
      case 61: case 63: case 65: return '10d';
      case 71: case 73: case 75: return '13d';
      case 80: case 81: case 82: return '09d';
      case 95: case 96: case 99: return '11d';
      default: return '01d';
    }
  }
}

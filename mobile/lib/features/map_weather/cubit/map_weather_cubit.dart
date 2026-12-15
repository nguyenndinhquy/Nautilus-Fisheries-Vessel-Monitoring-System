import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../weather_service.dart';
import 'map_weather_state.dart';

class MapWeatherCubit extends Cubit<MapWeatherState> {
  final WeatherService _weatherService;

  MapWeatherCubit(this._weatherService) : super(MapWeatherInitial());

  Future<void> initializeLocationAndWeather() async {
    try {
      emit(MapWeatherLoading());

      Position position = await _determinePosition();
      LatLng currentLocation = LatLng(position.latitude, position.longitude);

      // Fetch initial weather
      final weatherData = await _weatherService.getWeather(currentLocation);

      emit(MapWeatherLoaded(
        currentLocation: currentLocation,
        weatherData: weatherData,
      ));
    } catch (e) {
      emit(MapWeatherError(e.toString()));
    }
  }

  Future<void> fetchWeather(LatLng location) async {
    final currentState = state;
    if (currentState is MapWeatherLoaded) {
      // Optimistically keep showing current data while fetching new weather?
      // Or show a loading indicator? For now, let's just update the weather data.
      // To avoid full screen loading, we might want a separate status, 
      // but for simplicity, we'll just emit a new Loaded state when done.
      
      // Note: If we want to show a loading spinner specifically for the weather card,
      // we might need a more complex state or a separate Cubit. 
      // For this refactor, we'll keep it simple.
      
      try {
        final weatherData = await _weatherService.getWeather(location);
        emit(MapWeatherLoaded(
          currentLocation: currentState.currentLocation, // Keep map center? Or update? 
          // Usually tapping on map fetches weather for that point, but doesn't necessarily move "current location" marker.
          // However, the previous implementation didn't move the "current location" marker on tap, 
          // it just fetched weather.
          // But wait, the previous implementation's _fetchWeather didn't update _currentLocation.
          // It just updated _weatherData.
          
          // Let's assume we want to keep the "current location" (user's GPS) separate from "weather location".
          // BUT, the previous UI only had one marker: _currentLocation.
          // And onTap called _fetchWeather(point).
          
          // If we look at the previous code:
          // onTap: (tapPosition, point) { _fetchWeather(point); }
          // _fetchWeather just updated _weatherData.
          // It did NOT update _currentLocation.
          
          // So in the Loaded state, we might need to distinguish between "User Location" and "Selected Weather Location".
          // For now, to match previous behavior, let's assume the weather card shows weather for the "tapped" location,
          // but the marker stays at the user's location.
          
          weatherData: weatherData,
        ));
      } catch (e) {
        // If fetching weather fails, maybe just keep the old state or show a snackbar?
        // For now, let's emit error.
        emit(MapWeatherError("Failed to fetch weather: $e"));
      }
    }
  }
  
  // Helper to update location manually if needed (e.g. "My Location" button)
  Future<void> refreshLocation() async {
     await initializeLocationAndWeather();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition();
  }
}

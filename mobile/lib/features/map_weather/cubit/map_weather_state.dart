import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../weather_service.dart';

abstract class MapWeatherState extends Equatable {
  const MapWeatherState();

  @override
  List<Object?> get props => [];
}

class MapWeatherInitial extends MapWeatherState {}

class MapWeatherLoading extends MapWeatherState {}

class MapWeatherLoaded extends MapWeatherState {
  final LatLng currentLocation;
  final WeatherData? weatherData;

  const MapWeatherLoaded({
    required this.currentLocation,
    this.weatherData,
  });

  @override
  List<Object?> get props => [currentLocation, weatherData];
}

class MapWeatherError extends MapWeatherState {
  final String message;

  const MapWeatherError(this.message);

  @override
  List<Object?> get props => [message];
}

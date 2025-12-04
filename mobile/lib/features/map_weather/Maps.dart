import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'weather_service.dart';
import 'cached_tile_provider.dart';
import 'cubit/map_weather_cubit.dart';
import 'cubit/map_weather_state.dart';

class MapsPage extends StatelessWidget {
  const MapsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MapWeatherCubit(WeatherService())..initializeLocationAndWeather(),
      child: const MapsView(),
    );
  }
}

class MapsView extends StatefulWidget {
  const MapsView({super.key});

  @override
  State<MapsView> createState() => _MapsViewState();
}

class _MapsViewState extends State<MapsView> {
  final MapController _mapController = MapController();

  // Bounding Box Constants
  static final LatLng _swBound = LatLng(8.5, 104.4); // Mũi Cà Mau / Hà Tiên
  static final LatLng _neBound = LatLng(12.0, 107.5); // Đông Nam Bộ / Vũng Tàu
  // ignore: unused_field
  static final LatLngBounds _mapBounds = LatLngBounds(_swBound, _neBound);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Bản đồ & Thời tiết',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white.withOpacity(0.7),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.8),
                Colors.white.withOpacity(0.0),
              ],
            ),
          ),
        ),
      ),
      body: BlocConsumer<MapWeatherCubit, MapWeatherState>(
        listener: (context, state) {
          if (state is MapWeatherLoaded) {
            // Only move map on initial load or explicit refresh,
            // but here we might want to avoid jumping if user is panning.
            // For now, let's only move if it's the first load or we want to enforce it.
            // Actually, let's just let the user control the map mostly.
            // We can move it when the "My Location" button is pressed.
          }
        },
        builder: (context, state) {
          if (state is MapWeatherLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MapWeatherError) {
            return Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 56,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        context
                            .read<MapWeatherCubit>()
                            .initializeLocationAndWeather();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is MapWeatherLoaded) {
            return Stack(
              fit: StackFit.expand, // Ensure stack fills the screen
              children: [
                // 1. Map Layer
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: state.currentLocation,
                    initialZoom: 9.0,
                    onTap: (tapPosition, point) {
                      context.read<MapWeatherCubit>().fetchWeather(point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.quanlytauca',
                      tileProvider: CachedTileProvider(),
                      retinaMode: true, // Better quality on high density screens
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: state.currentLocation,
                          width: 80,
                          height: 80,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.redAccent,
                            size: 48,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // 2. Weather Card (Top Center)
                if (state.weatherData != null)
                  Positioned(
                    top: 100, // Below AppBar
                    left: 16,
                    right: 16,
                    child: _buildWeatherCard(state.weatherData!),
                  ),

                // 3. Map Controls (Bottom Right)
                Positioned(
                  bottom: 30,
                  right: 16,
                  child: _buildMapControls(context, state.currentLocation),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildWeatherCard(WeatherData weatherData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Weather Icon
          Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(8),
            child: Image.network(
              'https://openweathermap.org/img/wn/${weatherData.iconCode}@2x.png',
              width: 50,
              height: 50,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.cloud, size: 50, color: Colors.blueGrey),
            ),
          ),
          const SizedBox(width: 16),

          // Main Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weatherData.cityName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${weatherData.temperature.toStringAsFixed(1)}°C',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
                Text(
                  weatherData.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Details (Vertical Divider + Stats)
          Container(
            height: 50,
            width: 1,
            color: Colors.grey.shade300,
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (weatherData.humidity > 0) ...[
                Row(
                  children: [
                    const Icon(Icons.water_drop, size: 14, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      '${weatherData.humidity}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  const Icon(Icons.air, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${weatherData.windSpeed} m/s',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapControls(BuildContext context, LatLng currentLocation) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton.small(
          heroTag: "zoom_in",
          onPressed: () {
            final zoom = _mapController.camera.zoom + 1;
            _mapController.move(_mapController.camera.center, zoom);
          },
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          child: const Icon(Icons.add),
        ),
        const SizedBox(height: 8),
        FloatingActionButton.small(
          heroTag: "zoom_out",
          onPressed: () {
            final zoom = _mapController.camera.zoom - 1;
            _mapController.move(_mapController.camera.center, zoom);
          },
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          child: const Icon(Icons.remove),
        ),
        const SizedBox(height: 16),
        FloatingActionButton(
          heroTag: "my_location",
          onPressed: () {
            // Refresh location logic
            context.read<MapWeatherCubit>().refreshLocation();
            // Also move map to current location
            _mapController.move(currentLocation, 13.0);
          },
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          elevation: 4,
          child: const Icon(Icons.my_location),
        ),
      ],
    );
  }
}

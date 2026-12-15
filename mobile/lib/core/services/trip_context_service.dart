import 'package:shared_preferences/shared_preferences.dart';
import '../../features/trip_management/data/repositories/trip_repository.dart';

/// Service to manage current active trip context
/// Critical for preventing null tripId errors when creating fishing logs
class TripContextService {
  static const _currentTripKey = 'current_trip_id';

  /// Get current active trip ID
  /// Returns null if no trip is active or trip is no longer in_progress
  static Future<String?> getCurrentTripId() async {
    final prefs = await SharedPreferences.getInstance();
    final tripId = prefs.getString(_currentTripKey);

    // Validate trip is still active
    if (tripId != null) {
      final isActive = await _validateTripActive(tripId);
      if (!isActive) {
        await clearCurrentTrip();
        return null;
      }
    }

    return tripId;
  }

  /// Set current trip (when trip is started)
  static Future<void> setCurrentTrip(String tripId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentTripKey, tripId);
    print('✅ Current trip set: $tripId');
  }

  /// Clear current trip (when completed or cancelled)
  static Future<void> clearCurrentTrip() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentTripKey);
    print('🗑️ Current trip cleared');
  }

  /// Validate if trip is still in active status
  static Future<bool> _validateTripActive(String tripId) async {
    try {
      final repository = TripRepository(
        tripApi: null as dynamic, // Will use default
        databaseHelper: null as dynamic, // Will use default
      );

      final trip = await repository.getTripById(tripId);

      // Check if trip exists and is in_progress
      return trip != null && trip.tripStatus == 'in_progress';
    } catch (e) {
      print('⚠️ Trip validation failed: $e');
      return false;
    }
  }
}

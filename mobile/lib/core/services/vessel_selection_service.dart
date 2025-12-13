import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage currently selected vessel across app
class VesselSelectionService {
  static const String _selectedVesselIdKey = 'selected_vessel_id';
  static const String _selectedVesselNameKey = 'selected_vessel_name';

  /// Get currently selected vessel ID
  static Future<String?> getSelectedVesselId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedVesselIdKey);
  }

  /// Get currently selected vessel name
  static Future<String?> getSelectedVesselName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedVesselNameKey);
  }

  /// Set selected vessel
  static Future<void> setSelectedVessel({
    required String vesselId,
    String? vesselName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedVesselIdKey, vesselId);
    if (vesselName != null) {
      await prefs.setString(_selectedVesselNameKey, vesselName);
    }
  }

  /// Clear selected vessel
  static Future<void> clearSelectedVessel() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedVesselIdKey);
    await prefs.remove(_selectedVesselNameKey);
    print('🗑️ Cleared cached vessel selection');
  }

  /// Check if vessel is selected
  static Future<bool> hasSelectedVessel() async {
    final vesselId = await getSelectedVesselId();
    return vesselId != null &&
        vesselId.isNotEmpty &&
        vesselId != 'default_vessel';
  }
}

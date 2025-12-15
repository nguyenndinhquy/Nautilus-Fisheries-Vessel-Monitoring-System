import 'current_trip.dart';
import 'operational_state.dart';
import 'vessel_stats.dart';

/// Dashboard Response Model
///
/// Top-level model representing the complete dashboard data from backend.
/// Matches the new hybrid (flattened/grouped) API structure.
class DashboardResponse {
  final String vesselId;
  final String vesselName;
  final String vesselStatus; // Enum: active, maintenance, inactive
  final VesselStats stats;
  final OperationalState operationalState;
  final CurrentTrip? currentTrip; // Nullable - null if no active trip

  DashboardResponse({
    required this.vesselId,
    required this.vesselName,
    required this.vesselStatus,
    required this.stats,
    required this.operationalState,
    this.currentTrip,
  });

  /// Helper: Check if there's an active trip
  bool get hasActiveTrip => currentTrip != null;

  /// Parse from JSON (camelCase format from backend)
  /// Backend response: { status: "success", data: {...} }
  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      vesselId: json['vesselId'] as String,
      vesselName: json['vesselName'] as String,
      vesselStatus: json['vesselStatus'] as String,
      stats: VesselStats.fromJson(json['stats'] as Map<String, dynamic>),
      operationalState: OperationalState.fromJson(
        json['operationalState'] as Map<String, dynamic>,
      ),
      currentTrip: json['currentTrip'] != null
          ? CurrentTrip.fromJson(json['currentTrip'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vesselId': vesselId,
      'vesselName': vesselName,
      'vesselStatus': vesselStatus,
      'stats': stats.toJson(),
      'operationalState': operationalState.toJson(),
      if (currentTrip != null) 'currentTrip': currentTrip!.toJson(),
    };
  }
}

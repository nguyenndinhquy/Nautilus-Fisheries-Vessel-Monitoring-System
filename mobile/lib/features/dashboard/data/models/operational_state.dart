/// Operational State Model
///
/// Represents operational health indicators for a vessel.
/// Includes compliance status, last sync time, and active trip reference.
class OperationalState {
  final bool isCompliant;
  final DateTime lastSyncTime;
  final String? activeTripId; // Nullable

  OperationalState({
    required this.isCompliant,
    required this.lastSyncTime,
    this.activeTripId,
  });

  /// Check if sync is stale (more than 24 hours old)
  bool get isStaleSync {
    final now = DateTime.now();
    final difference = now.difference(lastSyncTime);
    return difference.inHours > 24;
  }

  /// Parse from JSON (camelCase format from backend)
  factory OperationalState.fromJson(Map<String, dynamic> json) {
    return OperationalState(
      isCompliant: json['isCompliant'] as bool,
      // Handle null lastSyncTime from backend (use current time as default)
      lastSyncTime: json['lastSyncTime'] != null
          ? DateTime.parse(json['lastSyncTime'] as String)
          : DateTime.now(),
      activeTripId: json['activeTripId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isCompliant': isCompliant,
      'lastSyncTime': lastSyncTime.toIso8601String(),
      if (activeTripId != null) 'activeTripId': activeTripId,
    };
  }
}

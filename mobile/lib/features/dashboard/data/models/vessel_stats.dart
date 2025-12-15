/// Vessel Stats Model
///
/// Represents the 2x2 stats grid data on the dashboard.
/// Contains trip count, catch weight, notifications, and expiring documents.
class VesselStats {
  final int totalTrips;
  final double totalCatchWeightKg;
  final int pendingNotifications;
  final int expiringDocuments;

  VesselStats({
    required this.totalTrips,
    required this.totalCatchWeightKg,
    required this.pendingNotifications,
    required this.expiringDocuments,
  });

  /// Parse from JSON (camelCase format from backend)
  factory VesselStats.fromJson(Map<String, dynamic> json) {
    return VesselStats(
      totalTrips: json['totalTrips'] as int,
      totalCatchWeightKg: (json['totalCatchWeightKg'] as num).toDouble(),
      pendingNotifications: json['pendingNotifications'] as int,
      expiringDocuments: json['expiringDocuments'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalTrips': totalTrips,
      'totalCatchWeightKg': totalCatchWeightKg,
      'pendingNotifications': pendingNotifications,
      'expiringDocuments': expiringDocuments,
    };
  }
}

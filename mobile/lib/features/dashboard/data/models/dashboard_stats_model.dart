class DashboardStatsModel {
  final int activeTripCount;
  final int totalTrips;
  final int unreadNotifications;
  final int expiringDocuments;
  final String? currentTripName;
  final String? currentTripStatus;
  final DateTime? tripStartDate;
  final DateTime? tripEndDate;
  final int activeFishingSessions;
  final double totalCatchWeight;

  DashboardStatsModel({
    required this.activeTripCount,
    required this.totalTrips,
    required this.unreadNotifications,
    required this.expiringDocuments,
    this.currentTripName,
    this.currentTripStatus,
    this.tripStartDate,
    this.tripEndDate,
    this.activeFishingSessions = 0,
    this.totalCatchWeight = 0.0,
  });

  // Helper getters
  bool get hasActiveTrip => currentTripName != null;

  int get tripDaysRemaining {
    if (tripEndDate == null) return 0;
    final diff = tripEndDate!.difference(DateTime.now());
    return diff.inDays > 0 ? diff.inDays : 0;
  }

  double get tripProgress {
    if (tripStartDate == null || tripEndDate == null) return 0.0;
    final total = tripEndDate!.difference(tripStartDate!).inDays;
    final elapsed = DateTime.now().difference(tripStartDate!).inDays;
    if (total <= 0) return 0.0;
    final progress = elapsed / total;
    return progress.clamp(0.0, 1.0);
  }

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      activeTripCount: json['active_trip_count'] ?? 0,
      totalTrips: json['total_trips'] ?? 0,
      unreadNotifications: json['unread_notifications'] ?? 0,
      expiringDocuments: json['expiring_documents'] ?? 0,
      currentTripName: json['current_trip_name'],
      currentTripStatus: json['current_trip_status'],
      tripStartDate: json['trip_start_date'] != null
          ? DateTime.parse(json['trip_start_date'])
          : null,
      tripEndDate: json['trip_end_date'] != null
          ? DateTime.parse(json['trip_end_date'])
          : null,
      activeFishingSessions: json['active_fishing_sessions'] ?? 0,
      totalCatchWeight: (json['total_catch_weight'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'active_trip_count': activeTripCount,
      'total_trips': totalTrips,
      'unread_notifications': unreadNotifications,
      'expiring_documents': expiringDocuments,
      if (currentTripName != null) 'current_trip_name': currentTripName,
      if (currentTripStatus != null) 'current_trip_status': currentTripStatus,
      if (tripStartDate != null)
        'trip_start_date': tripStartDate!.toIso8601String(),
      if (tripEndDate != null) 'trip_end_date': tripEndDate!.toIso8601String(),
      'active_fishing_sessions': activeFishingSessions,
      'total_catch_weight': totalCatchWeight,
    };
  }
}

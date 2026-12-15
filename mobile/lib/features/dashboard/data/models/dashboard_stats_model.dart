class DashboardStatsModel {
  final int activeTripCount;
  final int totalTrips;
  final int unreadNotifications;
  final int expiringDocuments;
  final String? currentTripId;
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
    this.currentTripId,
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

  /// Parse from backend API response (camelCase format)
  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    // Extract currentTrip nested object
    final currentTrip = json['currentTrip'] as Map<String, dynamic>?;

    return DashboardStatsModel(
      // Root level stats (camelCase)
      activeTripCount: json['activeTripCount'] ?? 0,
      totalTrips: json['totalTrips'] ?? 0,
      unreadNotifications: json['unreadNotifications'] ?? 0,
      expiringDocuments: json['expiringDocuments'] ?? 0,

      // Nested currentTrip data (null-safe)
      currentTripId: currentTrip?['tripId'],
      currentTripName: currentTrip?['tripName'],
      currentTripStatus: currentTrip?['tripStatus'],
      tripStartDate: currentTrip?['tripStartDate'] != null
          ? DateTime.parse(currentTrip!['tripStartDate'])
          : null,
      tripEndDate: currentTrip?['tripEndDate'] != null
          ? DateTime.parse(currentTrip!['tripEndDate'])
          : null,
      activeFishingSessions: currentTrip?['activeFishingSessions'] ?? 0,
      totalCatchWeight: (currentTrip?['totalCatchWeight'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activeTripCount': activeTripCount,
      'totalTrips': totalTrips,
      'unreadNotifications': unreadNotifications,
      'expiringDocuments': expiringDocuments,
      if (currentTripId != null || currentTripName != null)
        'currentTrip': {
          if (currentTripId != null) 'tripId': currentTripId,
          if (currentTripName != null) 'tripName': currentTripName,
          if (currentTripStatus != null) 'tripStatus': currentTripStatus,
          if (tripStartDate != null)
            'tripStartDate': tripStartDate!.toIso8601String(),
          if (tripEndDate != null)
            'tripEndDate': tripEndDate!.toIso8601String(),
          'activeFishingSessions': activeFishingSessions,
          'totalCatchWeight': totalCatchWeight,
        },
    };
  }
}

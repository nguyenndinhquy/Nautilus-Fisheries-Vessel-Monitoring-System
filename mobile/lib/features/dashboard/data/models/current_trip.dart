/// Current Trip Model
///
/// Represents an active trip in the dashboard.
/// This model is nullable - it will be null if there is no active trip.
class CurrentTrip {
  final String id;
  final String tripCode;
  final String departurePort;
  final DateTime departureTime;
  final String tripStatus;

  CurrentTrip({
    required this.id,
    required this.tripCode,
    required this.departurePort,
    required this.departureTime,
    required this.tripStatus,
  });

  /// Parse from JSON (camelCase format from backend)
  factory CurrentTrip.fromJson(Map<String, dynamic> json) {
    return CurrentTrip(
      id: json['id'] as String,
      tripCode: json['tripCode'] as String,
      departurePort: json['departurePort'] as String,
      departureTime: DateTime.parse(json['departureTime'] as String),
      tripStatus: json['tripStatus'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tripCode': tripCode,
      'departurePort': departurePort,
      'departureTime': departureTime.toIso8601String(),
      'tripStatus': tripStatus,
    };
  }
}

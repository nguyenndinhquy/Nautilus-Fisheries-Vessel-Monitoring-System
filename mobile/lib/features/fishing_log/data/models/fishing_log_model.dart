import 'package:uuid/uuid.dart';

/// Fishing log entry model with offline-first support
class FishingLogModel {
  final String id;
  final String tripId;
  final String? speciesCode;
  final double? catchWeightKg;
  final double? latitude;
  final double? longitude;
  final DateTime logTime;
  final String? notes;

  // API field (from server after upload)
  final String? photoUrl;

  // Local fields for offline-first
  final String? localPhotoPath; // Path to local photo before upload
  final int syncStatus; // 0: not synced, 1: synced

  FishingLogModel({
    required this.id,
    required this.tripId,
    this.speciesCode,
    this.catchWeightKg,
    this.latitude,
    this.longitude,
    required this.logTime,
    this.notes,
    this.photoUrl,
    this.localPhotoPath,
    this.syncStatus = 0,
  });

  /// Create from API JSON response
  factory FishingLogModel.fromJson(Map<String, dynamic> json) {
    return FishingLogModel(
      id: json['_id'] ?? json['id'] ?? '',
      tripId: json['tripId'] ?? json['trip_id'] ?? '',
      speciesCode: json['speciesCode'] ?? json['species_code'],
      catchWeightKg:
          json['catchWeightKg']?.toDouble() ??
          json['catch_weight_kg']?.toDouble(),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      logTime: json['logTime'] != null
          ? DateTime.parse(json['logTime'])
          : (json['log_time'] != null
                ? DateTime.parse(json['log_time'])
                : DateTime.now()),
      notes: json['notes'],
      photoUrl: json['photoUrl'] ?? json['photo_url'],
      syncStatus: 1, // Data from API is always synced
    );
  }

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'speciesCode': speciesCode,
      'catchWeightKg': catchWeightKg,
      'latitude': latitude,
      'longitude': longitude,
      'logTime': logTime.toIso8601String(),
      'notes': notes,
      if (photoUrl != null) 'photoUrl': photoUrl,
    };
  }

  /// Convert to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'speciesCode': speciesCode,
      'catchWeightKg': catchWeightKg,
      'latitude': latitude,
      'longitude': longitude,
      'logTime': logTime.toIso8601String(),
      'notes': notes,
      'photoUrl': photoUrl,
      'localPhotoPath': localPhotoPath,
      'syncStatus': syncStatus,
    };
  }

  /// Create from SQLite Map
  factory FishingLogModel.fromMap(Map<String, dynamic> map) {
    return FishingLogModel(
      id: map['id'] ?? '',
      tripId: map['tripId'] ?? '',
      speciesCode: map['speciesCode'],
      catchWeightKg: map['catchWeightKg']?.toDouble(),
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      logTime: map['logTime'] != null
          ? DateTime.parse(map['logTime'])
          : DateTime.now(),
      notes: map['notes'],
      photoUrl: map['photoUrl'],
      localPhotoPath: map['localPhotoPath'],
      syncStatus: map['syncStatus'] ?? 0,
    );
  }

  /// Create a new log with generated ID for offline creation
  factory FishingLogModel.createNew({
    required String tripId,
    String? speciesCode,
    double? catchWeightKg,
    double? latitude,
    double? longitude,
    DateTime? logTime,
    String? notes,
    String? localPhotoPath,
  }) {
    return FishingLogModel(
      id: const Uuid().v4(),
      tripId: tripId,
      speciesCode: speciesCode,
      catchWeightKg: catchWeightKg,
      latitude: latitude,
      longitude: longitude,
      logTime: logTime ?? DateTime.now(),
      notes: notes,
      localPhotoPath: localPhotoPath,
      syncStatus: 0, // Not synced yet
    );
  }

  /// Copy with updated fields
  FishingLogModel copyWith({
    String? id,
    String? tripId,
    String? speciesCode,
    double? catchWeightKg,
    double? latitude,
    double? longitude,
    DateTime? logTime,
    String? notes,
    String? photoUrl,
    String? localPhotoPath,
    int? syncStatus,
  }) {
    return FishingLogModel(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      speciesCode: speciesCode ?? this.speciesCode,
      catchWeightKg: catchWeightKg ?? this.catchWeightKg,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      logTime: logTime ?? this.logTime,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      localPhotoPath: localPhotoPath ?? this.localPhotoPath,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  /// Check if log is synced
  bool get isSynced => syncStatus == 1;

  /// Check if log has photo (either local or uploaded)
  bool get hasPhoto => localPhotoPath != null || photoUrl != null;

  /// Display weight in formatted string
  String get displayWeight =>
      catchWeightKg != null ? '${catchWeightKg!.toStringAsFixed(1)} kg' : 'N/A';

  /// Display location in formatted string
  String get displayLocation {
    if (latitude != null && longitude != null) {
      return '${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}';
    }
    return 'N/A';
  }
}

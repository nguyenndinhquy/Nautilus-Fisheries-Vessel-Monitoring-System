import 'package:intl/intl.dart';
import 'catch_record_model.dart';

class FishingSessionModel {
  final String id;
  final String tripId;
  final DateTime startTime;
  final DateTime? endTime;
  final double latitude;
  final double longitude;
  final String? notes;
  final List<CatchRecord> catches;

  FishingSessionModel({
    required this.id,
    required this.tripId,
    required this.startTime,
    this.endTime,
    required this.latitude,
    required this.longitude,
    this.notes,
    this.catches = const [],
  });

  // Computed properties
  double get totalWeight => catches.fold(0.0, (sum, catch_) => sum + catch_.weight);
  
  int get speciesCount => catches.length;
  
  bool get isActive => endTime == null;
  
  Duration? get duration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }

  String get formattedStartTime => DateFormat('HH:mm').format(startTime);
  
  String get formattedEndTime => endTime != null ? DateFormat('HH:mm').format(endTime!) : '---';
  
  String get formattedDate => DateFormat('dd/MM/yyyy').format(startTime);
  
  String get locationString => '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  factory FishingSessionModel.fromJson(Map<String, dynamic> json) {
    return FishingSessionModel(
      id: json['_id'] ?? json['id'] ?? '',
      tripId: json['trip_id'] ?? '',
      startTime: json['start_time'] != null 
          ? DateTime.parse(json['start_time']) 
          : DateTime.now(),
      endTime: json['end_time'] != null 
          ? DateTime.parse(json['end_time']) 
          : null,
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      notes: json['notes'],
      catches: (json['catches'] as List<dynamic>?)
              ?.map((c) => CatchRecord.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'trip_id': tripId,
      'start_time': startTime.toIso8601String(),
      if (endTime != null) 'end_time': endTime!.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      if (notes != null) 'notes': notes,
      'catches': catches.map((c) => c.toJson()).toList(),
    };
  }

  FishingSessionModel copyWith({
    String? id,
    String? tripId,
    DateTime? startTime,
    DateTime? endTime,
    double? latitude,
    double? longitude,
    String? notes,
    List<CatchRecord>? catches,
  }) {
    return FishingSessionModel(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
      catches: catches ?? this.catches,
    );
  }
}

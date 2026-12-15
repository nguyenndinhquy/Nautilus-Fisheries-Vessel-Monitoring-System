import 'package:flutter/material.dart';
import '../../../../core/enums/trip_enums.dart';

/// Trip model matching backend Prisma schema
/// Supports offline-first with SQLite sync
class TripModel {
  // Core fields from Prisma schema
  final String id;
  final String vesselId;
  final String? tripCode;
  final String? departurePort;
  final DateTime departureTime;
  final DateTime? expectedReturnTime;
  final DateTime? actualReturnTime;
  final TripStatus tripStatus;
  final ApprovalStatus approvalStatus;
  final String? approvedBy;
  final String? approvalNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  // Mobile-only fields
  final int syncStatus; // 0 = not synced, 1 = synced
  final String? vesselName; // Cached from vessel relation
  final String? vesselCode; // Cached from vessel relation
  final String? captainName; // Cached from vessel.owner relation

  // NEW: For create trip with crew assignment
  final List<String>? crewIds; // Only used when creating trip

  const TripModel({
    required this.id,
    required this.vesselId,
    this.tripCode,
    this.departurePort,
    required this.departureTime,
    this.expectedReturnTime,
    this.actualReturnTime,
    required this.tripStatus,
    required this.approvalStatus,
    this.approvedBy,
    this.approvalNotes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.syncStatus = 0,
    this.vesselName,
    this.vesselCode,
    this.captainName,
    this.crewIds, // NEW
  });

  // ========== JSON SERIALIZATION ==========

  /// Create from API JSON response
  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id'] ?? '',
      vesselId: json['vesselId'] ?? json['vessel_id'] ?? '',
      tripCode: json['tripCode'] ?? json['trip_code'],
      departurePort: json['departurePort'] ?? json['departure_port'],
      departureTime: json['departureTime'] != null
          ? DateTime.parse(json['departureTime'])
          : (json['departure_time'] != null
                ? DateTime.parse(json['departure_time'])
                : DateTime.now()),
      expectedReturnTime: json['expectedReturnTime'] != null
          ? DateTime.parse(json['expectedReturnTime'])
          : (json['expected_return_time'] != null
                ? DateTime.parse(json['expected_return_time'])
                : null),
      actualReturnTime: json['actualReturnTime'] != null
          ? DateTime.parse(json['actualReturnTime'])
          : (json['actual_return_time'] != null
                ? DateTime.parse(json['actual_return_time'])
                : null),
      tripStatus: json['tripStatus'] != null
          ? TripStatus.fromApiString(json['tripStatus'])
          : (json['trip_status'] != null
                ? TripStatus.fromApiString(json['trip_status'])
                : TripStatus.planned),
      approvalStatus: json['approvalStatus'] != null
          ? ApprovalStatus.fromApiString(json['approvalStatus'])
          : (json['approval_status'] != null
                ? ApprovalStatus.fromApiString(json['approval_status'])
                : ApprovalStatus.pending),
      approvedBy: json['approvedBy'] ?? json['approved_by'],
      approvalNotes: json['approvalNotes'] ?? json['approval_notes'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : (json['created_at'] != null
                ? DateTime.parse(json['created_at'])
                : DateTime.now()),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : (json['updated_at'] != null
                ? DateTime.parse(json['updated_at'])
                : DateTime.now()),
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'])
          : (json['deleted_at'] != null
                ? DateTime.parse(json['deleted_at'])
                : null),
      syncStatus: 1, // Data from API is always synced
      // Parse nested vessel data if available
      vesselName:
          json['vessel']?['vesselName'] ?? json['vessel']?['vessel_name'],
      vesselCode:
          json['vessel']?['vesselCode'] ?? json['vessel']?['vessel_code'],
      captainName:
          json['vessel']?['owner']?['fullName'] ??
          json['vessel']?['owner']?['full_name'],
    );
  }

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    final data = {
      'vesselId': vesselId,
      if (tripCode != null) 'tripCode': tripCode,
      if (departurePort != null) 'departurePort': departurePort,
      'departureTime': departureTime.toUtc().toIso8601String(),
      if (expectedReturnTime != null)
        'expectedReturnTime': expectedReturnTime!.toUtc().toIso8601String(),
      if (actualReturnTime != null)
        'actualReturnTime': actualReturnTime!.toUtc().toIso8601String(),
      'tripStatus': tripStatus.toApiString(),
      'approvalStatus': approvalStatus.toApiString(),
      if (approvedBy != null) 'approvedBy': approvedBy,
      if (approvalNotes != null) 'approvalNotes': approvalNotes,
    };

    print('DEBUG: Trip JSON: $data');
    return data;
  }

  /// Convert to JSON for creating new trip (without ID)
  Map<String, dynamic> toJsonForCreate() {
    final data = {
      'vesselId': vesselId,
      if (departurePort != null) 'departurePort': departurePort,
      'departureTime': departureTime.toUtc().toIso8601String(),
      if (expectedReturnTime != null)
        'expectedReturnTime': expectedReturnTime!.toUtc().toIso8601String(),
      // NEW: Include crewIds if provided
      if (crewIds != null && crewIds!.isNotEmpty) 'crewIds': crewIds,
    };

    print('DEBUG: Trip Create JSON: $data');
    return data;
  }

  // ========== SQLITE SERIALIZATION ==========

  /// Convert to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vesselId': vesselId,
      'tripCode': tripCode,
      'departurePort': departurePort,
      'departureTime': departureTime.toIso8601String(),
      'expectedReturnTime': expectedReturnTime?.toIso8601String(),
      'actualReturnTime': actualReturnTime?.toIso8601String(),
      'tripStatus': tripStatus.toApiString(),
      'approvalStatus': approvalStatus.toApiString(),
      'approvedBy': approvedBy,
      'approvalNotes': approvalNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
      'syncStatus': syncStatus,
      'vesselName': vesselName,
      'vesselCode': vesselCode,
      'captainName': captainName,
    };
  }

  /// Create from SQLite Map
  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'] ?? '',
      vesselId: map['vesselId'] ?? '',
      tripCode: map['tripCode'],
      departurePort: map['departurePort'],
      departureTime: map['departureTime'] != null
          ? DateTime.parse(map['departureTime'])
          : DateTime.now(),
      expectedReturnTime: map['expectedReturnTime'] != null
          ? DateTime.parse(map['expectedReturnTime'])
          : null,
      actualReturnTime: map['actualReturnTime'] != null
          ? DateTime.parse(map['actualReturnTime'])
          : null,
      tripStatus: map['tripStatus'] != null
          ? TripStatus.fromApiString(map['tripStatus'])
          : TripStatus.planned,
      approvalStatus: map['approvalStatus'] != null
          ? ApprovalStatus.fromApiString(map['approvalStatus'])
          : ApprovalStatus.pending,
      approvedBy: map['approvedBy'],
      approvalNotes: map['approvalNotes'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
      deletedAt: map['deletedAt'] != null
          ? DateTime.parse(map['deletedAt'])
          : null,
      syncStatus: map['syncStatus'] ?? 0,
      vesselName: map['vesselName'],
      vesselCode: map['vesselCode'],
      captainName: map['captainName'],
    );
  }

  // ========== COPY WITH ==========

  /// Copy with updated fields
  TripModel copyWith({
    String? id,
    String? vesselId,
    String? tripCode,
    String? departurePort,
    DateTime? departureTime,
    DateTime? expectedReturnTime,
    DateTime? actualReturnTime,
    TripStatus? tripStatus,
    ApprovalStatus? approvalStatus,
    String? approvedBy,
    String? approvalNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    int? syncStatus,
    String? vesselName,
    String? vesselCode,
    String? captainName,
  }) {
    return TripModel(
      id: id ?? this.id,
      vesselId: vesselId ?? this.vesselId,
      tripCode: tripCode ?? this.tripCode,
      departurePort: departurePort ?? this.departurePort,
      departureTime: departureTime ?? this.departureTime,
      expectedReturnTime: expectedReturnTime ?? this.expectedReturnTime,
      actualReturnTime: actualReturnTime ?? this.actualReturnTime,
      tripStatus: tripStatus ?? this.tripStatus,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      approvedBy: approvedBy ?? this.approvedBy,
      approvalNotes: approvalNotes ?? this.approvalNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      vesselName: vesselName ?? this.vesselName,
      vesselCode: vesselCode ?? this.vesselCode,
      captainName: captainName ?? this.captainName,
    );
  }

  // ========== HELPER METHODS ==========

  /// Check if trip is synced with server
  bool get isSynced => syncStatus == 1;

  /// Check if trip is deleted (soft delete)
  bool get isDeleted => deletedAt != null;

  /// Check if trip is active (planned, approved, or in progress)
  bool get isActive =>
      tripStatus == TripStatus.planned ||
      tripStatus == TripStatus.awaitingApproval ||
      tripStatus == TripStatus.approved ||
      tripStatus == TripStatus.inProgress;

  /// Check if approval is pending
  bool get isPendingApproval => approvalStatus == ApprovalStatus.pending;

  /// Check if approved
  bool get isApproved => approvalStatus == ApprovalStatus.approved;

  /// Check if rejected
  bool get isRejected => approvalStatus == ApprovalStatus.rejected;

  /// Check if trip is in progress
  bool get isInProgress => tripStatus == TripStatus.inProgress;

  /// Check if trip is completed
  bool get isCompleted => tripStatus == TripStatus.completed;

  /// Check if trip is cancelled
  bool get isCancelled => tripStatus == TripStatus.cancelled;

  /// Check if trip is returning
  bool get isReturning => tripStatus == TripStatus.returning;

  /// Check if trip is planned
  bool get isPlanned => tripStatus == TripStatus.planned;

  /// Backwards compatibility: combined status check
  /// Use for old code that checks trip.isPending
  bool get isPending =>
      tripStatus == TripStatus.planned ||
      tripStatus == TripStatus.awaitingApproval ||
      approvalStatus == ApprovalStatus.pending;

  /// Display formatted date range
  String get displayDates {
    final departure =
        '${departureTime.day}/${departureTime.month}/${departureTime.year}';
    if (expectedReturnTime != null) {
      final returnStr =
          '${expectedReturnTime!.day}/${expectedReturnTime!.month}/${expectedReturnTime!.year}';
      return '$departure - $returnStr';
    }
    return departure;
  }

  /// Calculate trip duration
  Duration? get duration {
    if (actualReturnTime != null) {
      return actualReturnTime!.difference(departureTime);
    } else if (expectedReturnTime != null) {
      return expectedReturnTime!.difference(departureTime);
    }
    return null;
  }

  /// Duration in days
  int? get durationInDays => duration?.inDays;

  /// Combined status text for display
  String get statusText => tripStatus.toDisplayString();

  /// Approval status text
  String get approvalStatusText => approvalStatus.toDisplayString();

  /// Combined status for display (for backwards compatibility)
  String get combinedStatusText =>
      '${approvalStatus.toDisplayString()} • ${tripStatus.toDisplayString()}';

  /// Get primary color based on current status
  Color get statusColor {
    // Priority: rejection > approval status > trip status
    if (approvalStatus == ApprovalStatus.rejected) {
      return approvalStatus.toColor();
    }
    return tripStatus.toColor();
  }
}

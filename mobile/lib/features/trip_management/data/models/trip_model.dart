class TripModel {
  final String id;
  final String vesselId;
  final String vesselName;
  final String captainName;
  final String status; // PENDING, APPROVED, REJECTED, IN_PROGRESS, COMPLETED
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final DateTime plannedDepartureDate;
  final DateTime? plannedReturnDate;
  final DateTime? actualDepartureDate;
  final DateTime? actualReturnDate;
  final String departurePort;
  final String fishingArea;
  final List<String> crewMemberIds;
  final int crewCount;
  final String? tripPermitId; // Links to DocumentModel
  final String? rejectionReason;
  final bool logbookEnabled;
  final int syncStatus; // 0: not synced, 1: synced (for offline-first)

  TripModel({
    required this.id,
    required this.vesselId,
    required this.vesselName,
    required this.captainName,
    required this.status,
    required this.requestedAt,
    this.approvedAt,
    required this.plannedDepartureDate,
    this.plannedReturnDate,
    this.actualDepartureDate,
    this.actualReturnDate,
    required this.departurePort,
    required this.fishingArea,
    required this.crewMemberIds,
    required this.crewCount,
    this.tripPermitId,
    this.rejectionReason,
    this.logbookEnabled = false,
    this.syncStatus = 1, // Default to synced for API data
  });

  /// Create from API JSON response
  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['_id'] ?? json['id'] ?? '',
      vesselId: json['vessel_id'] ?? '',
      vesselName: json['vessel_name'] ?? '',
      captainName: json['captain_name'] ?? '',
      status: json['status'] ?? 'PENDING',
      requestedAt: json['requested_at'] != null
          ? DateTime.parse(json['requested_at'])
          : DateTime.now(),
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'])
          : null,
      plannedDepartureDate: json['planned_departure_date'] != null
          ? DateTime.parse(json['planned_departure_date'])
          : DateTime.now(),
      plannedReturnDate: json['planned_return_date'] != null
          ? DateTime.parse(json['planned_return_date'])
          : null,
      actualDepartureDate: json['actual_departure_date'] != null
          ? DateTime.parse(json['actual_departure_date'])
          : null,
      actualReturnDate: json['actual_return_date'] != null
          ? DateTime.parse(json['actual_return_date'])
          : null,
      departurePort: json['departure_port'] ?? '',
      fishingArea: json['fishing_area'] ?? '',
      crewMemberIds: json['crew_member_ids'] != null
          ? List<String>.from(json['crew_member_ids'])
          : [],
      crewCount: json['crew_count'] ?? 0,
      tripPermitId: json['trip_permit_id'],
      rejectionReason: json['rejection_reason'],
      logbookEnabled: json['logbook_enabled'] ?? false,
      syncStatus: 1, // Data from API is always synced
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'vessel_id': vesselId,
      'vessel_name': vesselName,
      'captain_name': captainName,
      'status': status,
      'requested_at': requestedAt.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
      'planned_departure_date': plannedDepartureDate.toIso8601String(),
      'planned_return_date': plannedReturnDate?.toIso8601String(),
      'actual_departure_date': actualDepartureDate?.toIso8601String(),
      'actual_return_date': actualReturnDate?.toIso8601String(),
      'departure_port': departurePort,
      'fishing_area': fishingArea,
      'crew_member_ids': crewMemberIds,
      'crew_count': crewCount,
      'trip_permit_id': tripPermitId,
      'rejection_reason': rejectionReason,
      'logbook_enabled': logbookEnabled,
    };
  }

  // For creating new trip requests (without ID)
  Map<String, dynamic> toJsonForCreate() {
    return {
      'vessel_id': vesselId,
      'planned_departure_date': plannedDepartureDate.toIso8601String(),
      'planned_return_date': plannedReturnDate?.toIso8601String(),
      'departure_port': departurePort,
      'fishing_area': fishingArea,
      'crew_member_ids': crewMemberIds,
      'crew_count': crewCount,
    };
  }

  // Status helper methods
  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';
  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isCompleted => status == 'COMPLETED';

  // Active trip check
  bool get isActive => isPending || isApproved || isInProgress;

  // Display helpers
  String get statusText {
    switch (status) {
      case 'PENDING':
        return 'Chờ duyệt';
      case 'APPROVED':
        return 'Đã duyệt';
      case 'REJECTED':
        return 'Từ chối';
      case 'IN_PROGRESS':
        return 'Đang diễn ra';
      case 'COMPLETED':
        return 'Hoàn thành';
      default:
        return 'Không rõ';
    }
  }

  String get displayDates {
    final departure = '${plannedDepartureDate.day}/${plannedDepartureDate.month}/${plannedDepartureDate.year}';
    if (plannedReturnDate != null) {
      final returnStr = '${plannedReturnDate!.day}/${plannedReturnDate!.month}/${plannedReturnDate!.year}';
      return '$departure - $returnStr';
    }
    return departure;
  }

  Duration? get duration {
    if (actualDepartureDate != null && actualReturnDate != null) {
      return actualReturnDate!.difference(actualDepartureDate!);
    } else if (plannedReturnDate != null) {
      return plannedReturnDate!.difference(plannedDepartureDate);
    }
    return null;
  }

  int? get durationInDays => duration?.inDays;

  // ========== SQLite Methods ==========
  
  /// Create from SQLite Map
  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'] ?? '',
      vesselId: map['vesselId'] ?? '',
      vesselName: map['vesselName'] ?? '',
      captainName: map['captainName'] ?? '',
      status: map['status'] ?? 'PENDING',
      requestedAt: map['requestedAt'] != null
          ? DateTime.parse(map['requestedAt'])
          : DateTime.now(),
      approvedAt: map['approvedAt'] != null
          ? DateTime.parse(map['approvedAt'])
          : null,
      plannedDepartureDate: map['plannedDepartureDate'] != null
          ? DateTime.parse(map['plannedDepartureDate'])
          : DateTime.now(),
      plannedReturnDate: map['plannedReturnDate'] != null
          ? DateTime.parse(map['plannedReturnDate'])
          : null,
      actualDepartureDate: map['actualDepartureDate'] != null
          ? DateTime.parse(map['actualDepartureDate'])
          : null,
      actualReturnDate: map['actualReturnDate'] != null
          ? DateTime.parse(map['actualReturnDate'])
          : null,
      departurePort: map['departurePort'] ?? '',
      fishingArea: map['fishingArea'] ?? '',
      crewMemberIds: map['crewMemberIds'] != null
          ? (map['crewMemberIds'] as String).split(',')
          : [],
      crewCount: map['crewCount'] ?? 0,
      tripPermitId: map['tripPermitId'],
      rejectionReason: map['rejectionReason'],
      logbookEnabled: map['logbookEnabled'] == 1,
      syncStatus: map['syncStatus'] ?? 0,
    );
  }

  /// Convert to SQLite Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vesselId': vesselId,
      'vesselName': vesselName,
      'captainName': captainName,
      'status': status,
      'requestedAt': requestedAt.toIso8601String(),
      'approvedAt': approvedAt?.toIso8601String(),
      'plannedDepartureDate': plannedDepartureDate.toIso8601String(),
      'plannedReturnDate': plannedReturnDate?.toIso8601String(),
      'actualDepartureDate': actualDepartureDate?.toIso8601String(),
      'actualReturnDate': actualReturnDate?.toIso8601String(),
      'departurePort': departurePort,
      'fishingArea': fishingArea,
      'crewMemberIds': crewMemberIds.join(','), // Store as comma-separated string
      'crewCount': crewCount,
      'tripPermitId': tripPermitId,
      'rejectionReason': rejectionReason,
      'logbookEnabled': logbookEnabled ? 1 : 0,
      'syncStatus': syncStatus,
    };
  }

  /// Create a copy with updated fields
  TripModel copyWith({
    String? id,
    String? vesselId,
    String? vesselName,
    String? captainName,
    String? status,
    DateTime? requestedAt,
    DateTime? approvedAt,
    DateTime? plannedDepartureDate,
    DateTime? plannedReturnDate,
    DateTime? actualDepartureDate,
    DateTime? actualReturnDate,
    String? departurePort,
    String? fishingArea,
    List<String>? crewMemberIds,
    int? crewCount,
    String? tripPermitId,
    String? rejectionReason,
    bool? logbookEnabled,
    int? syncStatus,
  }) {
    return TripModel(
      id: id ?? this.id,
      vesselId: vesselId ?? this.vesselId,
      vesselName: vesselName ?? this.vesselName,
      captainName: captainName ?? this.captainName,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      plannedDepartureDate: plannedDepartureDate ?? this.plannedDepartureDate,
      plannedReturnDate: plannedReturnDate ?? this.plannedReturnDate,
      actualDepartureDate: actualDepartureDate ?? this.actualDepartureDate,
      actualReturnDate: actualReturnDate ?? this.actualReturnDate,
      departurePort: departurePort ?? this.departurePort,
      fishingArea: fishingArea ?? this.fishingArea,
      crewMemberIds: crewMemberIds ?? this.crewMemberIds,
      crewCount: crewCount ?? this.crewCount,
      tripPermitId: tripPermitId ?? this.tripPermitId,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      logbookEnabled: logbookEnabled ?? this.logbookEnabled,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}

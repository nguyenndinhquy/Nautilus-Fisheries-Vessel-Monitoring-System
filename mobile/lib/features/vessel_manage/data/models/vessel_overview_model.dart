class VesselOverviewModel {
  final String vesselId;
  final String vesselName;
  final String registrationNumber;
  final int totalDocuments;
  final int totalCrew;
  final int expiringDocuments;

  VesselOverviewModel({
    required this.vesselId,
    required this.vesselName,
    required this.registrationNumber,
    required this.totalDocuments,
    required this.totalCrew,
    required this.expiringDocuments,
  });

  factory VesselOverviewModel.fromJson(Map<String, dynamic> json) {
    return VesselOverviewModel(
      vesselId: json['vessel_id'] ?? json['_id'] ?? '',
      vesselName: json['vessel_name'] ?? json['name'] ?? '',
      registrationNumber: json['registration_number'] ?? '',
      totalDocuments: json['total_documents'] ?? 0,
      totalCrew: json['total_crew'] ?? 0,
      expiringDocuments: json['expiring_documents'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vessel_id': vesselId,
      'vessel_name': vesselName,
      'registration_number': registrationNumber,
      'total_documents': totalDocuments,
      'total_crew': totalCrew,
      'expiring_documents': expiringDocuments,
    };
  }
}

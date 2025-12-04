class VesselModel {
  final String id;
  final String name;
  final String registrationNumber;
  final String ownerName;
  final double length;
  final int enginePower;
  final int manufacturingYear;
  final String? ownerId;

  VesselModel({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.ownerName,
    required this.length,
    required this.enginePower,
    required this.manufacturingYear,
    this.ownerId,
  });

  factory VesselModel.fromJson(Map<String, dynamic> json) {
    return VesselModel(
      id: json['id'] ?? json['_id'] ?? '',
      // Backend returns 'vesselName' not 'name'
      name: json['vesselName'] ?? json['name'] ?? '',
      // Backend returns 'vesselCode' not 'registration_number'
      registrationNumber: json['vesselCode'] ?? json['registration_number'] ?? '',
      // Get owner name from nested 'owner' object or fallback
      ownerName: json['owner']?['username'] ?? json['owner_name'] ?? '',
      // Backend returns 'lengthMeters' as string
      length: double.tryParse(json['lengthMeters']?.toString() ?? '0') ?? 
              (json['length'] ?? 0).toDouble(),
      // Backend returns 'enginePowerHp'
      enginePower: json['enginePowerHp'] ?? json['engine_power'] ?? 0,
      // Backend returns 'buildYear'
      manufacturingYear: json['buildYear'] ?? json['manufacturing_year'] ?? 0,
      ownerId: json['ownerId'] ?? json['owner_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vesselName': name,
      'vesselCode': registrationNumber,
      'owner_name': ownerName,
      'lengthMeters': length.toString(),
      'enginePowerHp': enginePower,
      'buildYear': manufacturingYear,
      'ownerId': ownerId,
    };
  }
}

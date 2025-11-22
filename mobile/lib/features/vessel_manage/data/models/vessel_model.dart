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
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      registrationNumber: json['registration_number'] ?? '',
      ownerName: json['owner_name'] ?? '',
      length: (json['length'] ?? 0).toDouble(),
      enginePower: json['engine_power'] ?? 0,
      manufacturingYear: json['manufacturing_year'] ?? 0,
      ownerId: json['owner_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'registration_number': registrationNumber,
      'owner_name': ownerName,
      'length': length,
      'engine_power': enginePower,
      'manufacturing_year': manufacturingYear,
      'owner_id': ownerId,
    };
  }
}

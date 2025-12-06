import 'crew_role.dart';

class CrewMemberModel {
  final String id;
  final String name;
  final String position;
  final String phone;
  final String? email;
  final String? emergencyContact;
  final String? photoUrl;
  final String? citizenId;
  final DateTime? dateOfBirth;
  final String? address;
  final String? certificationNumber;
  final CrewRole? role; // Vai trò của thuyền viên

  CrewMemberModel({
    required this.id,
    required this.name,
    required this.position,
    required this.phone,
    this.email,
    this.emergencyContact,
    this.photoUrl,
    this.citizenId,
    this.dateOfBirth,
    this.address,
    this.certificationNumber,
    this.role,
  });

  factory CrewMemberModel.fromJson(Map<String, dynamic> json) {
    return CrewMemberModel(
      id: json['id'] ?? json['_id'] ?? '',
      // Backend returns 'fullName' not 'name'
      name: json['fullName'] ?? json['name'] ?? '',
      // Backend returns 'roleOnVessel' not 'position'
      position: json['roleOnVessel'] ?? json['position'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      emergencyContact: json['emergency_contact'] ?? json['emergencyContact'],
      photoUrl: json['photoUrl'] ?? json['photo_url'],
      citizenId: json['citizenId'] ?? json['citizen_id'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'])
          : null,
      address: json['address'],
      certificationNumber:
          json['certificationNumber'] ?? json['certification_number'],
      // Parse role from API (backend returns uppercase string)
      role: CrewRoleExtension.fromString(json['role']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': name,
      'roleOnVessel': position,
      'phone': phone,
      'email': email,
      'emergencyContact': emergencyContact,
      'photoUrl': photoUrl,
      'citizenId': citizenId,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'address': address,
      'certificationNumber': certificationNumber,
      'role': role?.toApiString(),
    };
  }

  // For creating new crew member without ID
  Map<String, dynamic> toJsonForCreate() {
    return {
      'fullName': name,
      'roleOnVessel': position,
      'phone': phone,
      'email': email,
      'emergencyContact': emergencyContact,
      'photoUrl': photoUrl,
      'citizenId': citizenId,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'address': address,
      'certificationNumber': certificationNumber,
      'role': role?.toApiString(),
    };
  }
}

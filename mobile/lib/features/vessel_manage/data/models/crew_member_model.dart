class CrewMemberModel {
  final String id;
  final String name;
  final String position;
  final String phone;
  final String? email;
  final String? emergencyContact;

  CrewMemberModel({
    required this.id,
    required this.name,
    required this.position,
    required this.phone,
    this.email,
    this.emergencyContact,
  });

  factory CrewMemberModel.fromJson(Map<String, dynamic> json) {
    return CrewMemberModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      emergencyContact: json['emergency_contact'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'position': position,
      'phone': phone,
      'email': email,
      'emergency_contact': emergencyContact,
    };
  }

  // For creating new crew member without ID
  Map<String, dynamic> toJsonForCreate() {
    return {
      'name': name,
      'position': position,
      'phone': phone,
      'email': email,
      'emergency_contact': emergencyContact,
    };
  }
}

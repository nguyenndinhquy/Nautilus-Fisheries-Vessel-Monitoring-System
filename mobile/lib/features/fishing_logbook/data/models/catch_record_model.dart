class CatchRecord {
  final String id;
  final String sessionId;
  final String speciesName;
  final double weight; // kg
  final int? quantity; // Optional number of fish
  final String? grade; // Optional: A, B, C
  final String? notes;

  CatchRecord({
    required this.id,
    required this.sessionId,
    required this.speciesName,
    required this.weight,
    this.quantity,
    this.grade,
    this.notes,
  });

  factory CatchRecord.fromJson(Map<String, dynamic> json) {
    return CatchRecord(
      id: json['_id'] ?? json['id'] ?? '',
      sessionId: json['session_id'] ?? '',
      speciesName: json['species_name'] ?? '',
      weight: (json['weight'] ?? 0).toDouble(),
      quantity: json['quantity'],
      grade: json['grade'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'session_id': sessionId,
      'species_name': speciesName,
      'weight': weight,
      if (quantity != null) 'quantity': quantity,
      if (grade != null) 'grade': grade,
      if (notes != null) 'notes': notes,
    };
  }

  CatchRecord copyWith({
    String? id,
    String? sessionId,
    String? speciesName,
    double? weight,
    int? quantity,
    String? grade,
    String? notes,
  }) {
    return CatchRecord(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      speciesName: speciesName ?? this.speciesName,
      weight: weight ?? this.weight,
      quantity: quantity ?? this.quantity,
      grade: grade ?? this.grade,
      notes: notes ?? this.notes,
    );
  }
}

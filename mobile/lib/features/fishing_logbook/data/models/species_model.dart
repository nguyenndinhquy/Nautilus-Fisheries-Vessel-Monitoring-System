/// Species model for master data
class SpeciesModel {
  final String code;
  final String speciesName;
  final String? scientificName;
  final String? category;

  SpeciesModel({
    required this.code,
    required this.speciesName,
    this.scientificName,
    this.category,
  });

  factory SpeciesModel.fromJson(Map<String, dynamic> json) {
    return SpeciesModel(
      code: json['code'] as String,
      speciesName: json['speciesName'] as String,
      scientificName: json['scientificName'] as String?,
      category: json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'speciesName': speciesName,
      'scientificName': scientificName,
      'category': category,
    };
  }

  /// Check if this is the "Other" species option
  bool get isOther => code == 'OTH';

  @override
  String toString() => 'SpeciesModel(code: $code, name: $speciesName)';
}

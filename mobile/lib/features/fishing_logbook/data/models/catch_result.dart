import 'catch_record_model.dart';

/// Result object returned from AddCatchDialog
class CatchResult {
  final String speciesCode;
  final String speciesName;
  final double weight;
  final int? quantity;
  final String? grade;
  final String? notes; // Required if speciesCode == 'OTH'
  final String? localPhotoPath;

  CatchResult({
    required this.speciesCode,
    required this.speciesName,
    required this.weight,
    this.quantity,
    this.grade,
    this.notes,
    this.localPhotoPath,
  });

  /// Convert to CatchRecord for session
  CatchRecord toCatchRecord(String sessionId) {
    return CatchRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: sessionId,
      speciesName: speciesName,
      weight: weight,
      quantity: quantity,
      grade: grade,
      notes: notes,
      localPhotoPath: localPhotoPath,
    );
  }

  @override
  String toString() {
    return 'CatchResult(code: $speciesCode, name: $speciesName, weight: ${weight}kg)';
  }
}

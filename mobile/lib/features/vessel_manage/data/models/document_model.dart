class DocumentModel {
  final String id;
  final String name;
  final String type;
  final DateTime expiryDate;
  final String status; // pending, approved, rejected
  final String? fileUrl;
  final String? fileType; // image, pdf
  final DateTime? submittedAt;
  final DateTime? approvedAt;

  DocumentModel({
    required this.id,
    required this.name,
    required this.type,
    required this.expiryDate,
    this.status = 'approved', // Default to approved for existing docs
    this.fileUrl,
    this.fileType,
    this.submittedAt,
    this.approvedAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'])
          : DateTime.now(),
      status: json['status'] ?? 'approved',
      fileUrl: json['file_url'],
      fileType: json['file_type'],
      submittedAt: json['submitted_at'] != null
          ? DateTime.parse(json['submitted_at'])
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'type': type,
      'expiry_date': expiryDate.toIso8601String(),
      'status': status,
      'file_url': fileUrl,
      'file_type': fileType,
      'submitted_at': submittedAt?.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
    };
  }

  // For creating new documents (without ID)
  Map<String, dynamic> toJsonForCreate() {
    return {
      'name': name,
      'type': type,
      'expiry_date': expiryDate.toIso8601String(),
    };
  }

  // Helper methods for status checking
  bool get isExpired => DateTime.now().isAfter(expiryDate);
  
  bool get isExpiringSoon => !isExpired && expiresIn.inDays < 30;
  
  Duration get expiresIn => expiryDate.difference(DateTime.now());
  
  String get expiryStatusText {
    if (isExpired) return 'Hết hạn';
    if (isExpiringSoon) return 'Sắp hết hạn';
    return 'Còn hạn';
  }

  // Approval status helpers
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  String get approvalStatusText {
    switch (status) {
      case 'pending':
        return 'Chờ duyệt';
      case 'approved':
        return 'Đã duyệt';
      case 'rejected':
        return 'Từ chối';
      default:
        return 'Không rõ';
    }
  }
}

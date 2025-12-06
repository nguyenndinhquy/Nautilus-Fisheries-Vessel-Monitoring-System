import 'package:flutter/material.dart';

/// Enum định nghĩa các vai trò của thuyền viên trên tàu
enum CrewRole {
  CAPTAIN, // Thuyền trưởng (chức danh trên tàu)
  CHIEF_ENGINEER, // Máy trưởng
  FIRST_MATE, // Thuyền phó
  DECKHAND, // Thủy thủ
  COOK, // Đầu bếp
}

/// Extension methods cho CrewRole
extension CrewRoleExtension on CrewRole {
  /// Lấy tên hiển thị bằng tiếng Việt
  String get displayName {
    switch (this) {
      case CrewRole.CAPTAIN:
        return 'Thuyền trưởng';
      case CrewRole.CHIEF_ENGINEER:
        return 'Máy trưởng';
      case CrewRole.FIRST_MATE:
        return 'Thuyền phó';
      case CrewRole.DECKHAND:
        return 'Thủy thủ';
      case CrewRole.COOK:
        return 'Đầu bếp';
    }
  }

  /// Lấy màu sắc cho badge theo vai trò
  Color get color {
    switch (this) {
      case CrewRole.CAPTAIN:
        return const Color(0xFF3B82F6); // Blue
      case CrewRole.CHIEF_ENGINEER:
        return const Color(0xFFF97316); // Orange
      case CrewRole.FIRST_MATE:
        return const Color(0xFF10B981); // Green
      case CrewRole.DECKHAND:
        return const Color(0xFF6B7280); // Gray
      case CrewRole.COOK:
        return const Color(0xFF8B5CF6); // Purple
    }
  }

  /// Lấy màu nền nhạt cho badge
  Color get backgroundColor {
    switch (this) {
      case CrewRole.CAPTAIN:
        return const Color(0xFFDBEAFE); // Light Blue
      case CrewRole.CHIEF_ENGINEER:
        return const Color(0xFFFFEDD5); // Light Orange
      case CrewRole.FIRST_MATE:
        return const Color(0xFFD1FAE5); // Light Green
      case CrewRole.DECKHAND:
        return const Color(0xFFF3F4F6); // Light Gray
      case CrewRole.COOK:
        return const Color(0xFFEDE9FE); // Light Purple
    }
  }

  /// Convert từ string (từ API) sang enum
  static CrewRole? fromString(String? value) {
    if (value == null) return null;

    try {
      return CrewRole.values.firstWhere(
        (role) => role.name.toUpperCase() == value.toUpperCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Convert enum sang string (để gửi lên API)
  String toApiString() {
    return name.toUpperCase();
  }
}

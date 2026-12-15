import 'package:flutter/material.dart';

/// Trip status enum matching backend Prisma schema
enum TripStatus {
  planned,
  awaitingApproval,
  approved,
  inProgress,
  returning,
  completed,
  cancelled;

  /// Convert to backend API value
  String toApiString() {
    switch (this) {
      case TripStatus.planned:
        return 'planned';
      case TripStatus.awaitingApproval:
        return 'awaiting_approval';
      case TripStatus.approved:
        return 'approved';
      case TripStatus.inProgress:
        return 'in_progress';
      case TripStatus.returning:
        return 'returning';
      case TripStatus.completed:
        return 'completed';
      case TripStatus.cancelled:
        return 'cancelled';
    }
  }

  /// Parse from backend API value
  static TripStatus fromApiString(String value) {
    switch (value) {
      case 'planned':
        return TripStatus.planned;
      case 'awaiting_approval':
        return TripStatus.awaitingApproval;
      case 'approved':
        return TripStatus.approved;
      case 'in_progress':
        return TripStatus.inProgress;
      case 'returning':
        return TripStatus.returning;
      case 'completed':
        return TripStatus.completed;
      case 'cancelled':
        return TripStatus.cancelled;
      default:
        return TripStatus.planned;
    }
  }

  /// Display text in Vietnamese
  String toDisplayString() {
    switch (this) {
      case TripStatus.planned:
        return 'Đã lên kế hoạch';
      case TripStatus.awaitingApproval:
        return 'Chờ phê duyệt';
      case TripStatus.approved:
        return 'Đã phê duyệt';
      case TripStatus.inProgress:
        return 'Đang diễn ra';
      case TripStatus.returning:
        return 'Đang trở về';
      case TripStatus.completed:
        return 'Hoàn thành';
      case TripStatus.cancelled:
        return 'Đã hủy';
    }
  }

  /// Get color for status badge
  Color toColor() {
    switch (this) {
      case TripStatus.planned:
        return const Color(0xFF3B82F6); // Blue
      case TripStatus.awaitingApproval:
        return const Color(0xFFF59E0B); // Amber
      case TripStatus.approved:
        return const Color(0xFF10B981); // Green
      case TripStatus.inProgress:
        return const Color(0xFF5A8DEE); // Blue
      case TripStatus.returning:
        return const Color(0xFF8B5CF6); // Purple
      case TripStatus.completed:
        return const Color(0xFF718096); // Gray
      case TripStatus.cancelled:
        return const Color(0xFFEF4444); // Red
    }
  }

  /// Get icon for status
  IconData toIcon() {
    switch (this) {
      case TripStatus.planned:
        return Icons.event_outlined;
      case TripStatus.awaitingApproval:
        return Icons.pending_outlined;
      case TripStatus.approved:
        return Icons.check_circle_outline;
      case TripStatus.inProgress:
        return Icons.sailing;
      case TripStatus.returning:
        return Icons.arrow_back;
      case TripStatus.completed:
        return Icons.done_all;
      case TripStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }
}

/// Approval status enum matching backend Prisma schema
enum ApprovalStatus {
  pending,
  approved,
  rejected;

  /// Convert to backend API value
  String toApiString() {
    switch (this) {
      case ApprovalStatus.pending:
        return 'pending';
      case ApprovalStatus.approved:
        return 'approved';
      case ApprovalStatus.rejected:
        return 'rejected';
    }
  }

  /// Parse from backend API value
  static ApprovalStatus fromApiString(String value) {
    switch (value) {
      case 'pending':
        return ApprovalStatus.pending;
      case 'approved':
        return ApprovalStatus.approved;
      case 'rejected':
        return ApprovalStatus.rejected;
      default:
        return ApprovalStatus.pending;
    }
  }

  /// Display text in Vietnamese
  String toDisplayString() {
    switch (this) {
      case ApprovalStatus.pending:
        return 'Chờ duyệt';
      case ApprovalStatus.approved:
        return 'Đã duyệt';
      case ApprovalStatus.rejected:
        return 'Từ chối';
    }
  }

  /// Get color for status badge
  Color toColor() {
    switch (this) {
      case ApprovalStatus.pending:
        return const Color(0xFFF59E0B); // Amber
      case ApprovalStatus.approved:
        return const Color(0xFF10B981); // Green
      case ApprovalStatus.rejected:
        return const Color(0xFFEF4444); // Red
    }
  }

  /// Get icon for status
  IconData toIcon() {
    switch (this) {
      case ApprovalStatus.pending:
        return Icons.pending_outlined;
      case ApprovalStatus.approved:
        return Icons.check_circle;
      case ApprovalStatus.rejected:
        return Icons.cancel;
    }
  }
}

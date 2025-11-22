import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum NotificationType {
  tripApproved,
  tripRejected,
  tripStarted,
  tripCompleted,
  documentApproved,
  documentRejected,
  documentExpiring,
  systemAlert,
}

class NotificationModel {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.data,
  });

  // Get icon based on notification type
  IconData get icon {
    switch (type) {
      case NotificationType.tripApproved:
        return Icons.check_circle_outline;
      case NotificationType.tripRejected:
        return Icons.cancel_outlined;
      case NotificationType.tripStarted:
        return Icons.sailing;
      case NotificationType.tripCompleted:
        return Icons.flag_outlined;
      case NotificationType.documentApproved:
        return Icons.verified_outlined;
      case NotificationType.documentRejected:
        return Icons.error_outline;
      case NotificationType.documentExpiring:
        return Icons.schedule;
      case NotificationType.systemAlert:
        return Icons.notifications_active_outlined;
    }
  }

  // Get color based on notification type
  Color get color {
    switch (type) {
      case NotificationType.tripApproved:
      case NotificationType.documentApproved:
        return const Color(0xFF10B981); // Green
      case NotificationType.tripRejected:
      case NotificationType.documentRejected:
        return const Color(0xFFEF4444); // Red
      case NotificationType.tripStarted:
      case NotificationType.tripCompleted:
        return const Color(0xFF5A8DEE); // Blue
      case NotificationType.documentExpiring:
        return const Color(0xFFF59E0B); // Orange
      case NotificationType.systemAlert:
        return const Color(0xFF8B5CF6); // Purple
    }
  }

  // Get formatted time
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy').format(createdAt);
    }
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['user_id'] ?? '',
      type: _typeFromString(json['type'] ?? 'SYSTEM_ALERT'),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      isRead: json['is_read'] ?? false,
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user_id': userId,
      'type': _typeToString(type),
      'title': title,
      'message': message,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
      if (data != null) 'data': data,
    };
  }

  static NotificationType _typeFromString(String typeString) {
    switch (typeString) {
      case 'TRIP_APPROVED':
        return NotificationType.tripApproved;
      case 'TRIP_REJECTED':
        return NotificationType.tripRejected;
      case 'TRIP_STARTED':
        return NotificationType.tripStarted;
      case 'TRIP_COMPLETED':
        return NotificationType.tripCompleted;
      case 'DOCUMENT_APPROVED':
        return NotificationType.documentApproved;
      case 'DOCUMENT_REJECTED':
        return NotificationType.documentRejected;
      case 'DOCUMENT_EXPIRING':
        return NotificationType.documentExpiring;
      default:
        return NotificationType.systemAlert;
    }
  }

  static String _typeToString(NotificationType type) {
    switch (type) {
      case NotificationType.tripApproved:
        return 'TRIP_APPROVED';
      case NotificationType.tripRejected:
        return 'TRIP_REJECTED';
      case NotificationType.tripStarted:
        return 'TRIP_STARTED';
      case NotificationType.tripCompleted:
        return 'TRIP_COMPLETED';
      case NotificationType.documentApproved:
        return 'DOCUMENT_APPROVED';
      case NotificationType.documentRejected:
        return 'DOCUMENT_REJECTED';
      case NotificationType.documentExpiring:
        return 'DOCUMENT_EXPIRING';
      case NotificationType.systemAlert:
        return 'SYSTEM_ALERT';
    }
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? message,
    DateTime? createdAt,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }
}

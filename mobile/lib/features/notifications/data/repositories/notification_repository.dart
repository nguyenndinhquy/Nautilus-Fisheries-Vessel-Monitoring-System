import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notification_model.dart';

class NotificationRepository {
  final String baseUrl;
  final http.Client client;

  NotificationRepository({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Get all notifications for a user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/users/$userId/notifications'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final notifications = (data['data'] as List)
            .map((n) => NotificationModel.fromJson(n))
            .toList();
        return notifications;
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading notifications: $e');
    }
  }

  /// Mark a notification as read
  Future<NotificationModel> markAsRead(String notificationId) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/api/notifications/$notificationId/read'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return NotificationModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to mark as read: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error marking as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/api/users/$userId/notifications/read-all'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to mark all as read: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error marking all as read: $e');
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/notifications/$notificationId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete notification: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting notification: $e');
    }
  }

  /// Get unread count
  Future<int> getUnreadCount(String userId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/users/$userId/notifications/unread-count'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['count'] ?? 0;
      } else {
        throw Exception('Failed to get unread count: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting unread count: $e');
    }
  }

  // ==================== MOCK METHODS ====================

  /// Mock: Get notifications
  Future<List<NotificationModel>> getMockNotifications(String userId) async {
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();

    return [
      // Today - Trip approved
      NotificationModel(
        id: '1',
        userId: userId,
        type: NotificationType.tripApproved,
        title: 'Yêu cầu chuyến đi đã được phê duyệt',
        message: 'Chuyến đi tới vùng biển Tây Nam đã được phê duyệt',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: false,
        data: {'tripId': 'trip_123'},
      ),

      // Today - Document expiring
      NotificationModel(
        id: '2',
        userId: userId,
        type: NotificationType.documentExpiring,
        title: 'Giấy phép sắp hết hạn',
        message: 'Giấy phép khai thác sẽ hết hạn vào 15/12/2025',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: false,
        data: {'documentId': 'doc_456'},
      ),

      // Yesterday - Document approved
      NotificationModel(
        id: '3',
        userId: userId,
        type: NotificationType.documentApproved,
        title: 'Giấy tờ đã được duyệt',
        message: 'Giấy đăng ký tàu đã được phê duyệt',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        isRead: true,
        data: {'documentId': 'doc_789'},
      ),

      // Yesterday - Trip started
      NotificationModel(
        id: '4',
        userId: userId,
        type: NotificationType.tripStarted,
        title: 'Chuyến đi đã bắt đầu',
        message: 'Chuyến đi tới vùng biển Tây Nam đã bắt đầu',
        createdAt: now.subtract(const Duration(days: 1, hours: 8)),
        isRead: true,
        data: {'tripId': 'trip_100'},
      ),

      // 2 days ago - Trip rejected
      NotificationModel(
        id: '5',
        userId: userId,
        type: NotificationType.tripRejected,
        title: 'Yêu cầu chuyến đi bị từ chối',
        message: 'Chuyến đi tới vùng biển Đông Nam bị từ chối do thiếu giấy tờ',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
        data: {'tripId': 'trip_99'},
      ),

      // 3 days ago - Trip completed
      NotificationModel(
        id: '6',
        userId: userId,
        type: NotificationType.tripCompleted,
        title: 'Chuyến đi đã hoàn thành',
        message: 'Chuyến đi đã kết thúc thành công',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
        data: {'tripId': 'trip_98'},
      ),

      // 4 days ago - System alert
      NotificationModel(
        id: '7',
        userId: userId,
        type: NotificationType.systemAlert,
        title: 'Cập nhật hệ thống',
        message: 'Hệ thống sẽ bảo trì vào 25/11/2025 từ 00:00 - 02:00',
        createdAt: now.subtract(const Duration(days: 4)),
        isRead: true,
      ),

      // 5 days ago - Document rejected
      NotificationModel(
        id: '8',
        userId: userId,
        type: NotificationType.documentRejected,
        title: 'Giấy tờ bị từ chối',
        message: 'Giấy bảo hiểm bị từ chối do thông tin không chính xác',
        createdAt: now.subtract(const Duration(days: 5)),
        isRead: true,
        data: {'documentId': 'doc_111'},
      ),
    ];
  }

  /// Mock: Mark as read
  Future<NotificationModel> markMockAsRead(
    String notificationId,
    NotificationModel notification,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return notification.copyWith(isRead: true);
  }

  /// Mock: Mark all as read
  Future<void> markAllMockAsRead(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Success - no return
  }

  /// Mock: Delete notification
  Future<void> deleteMockNotification(String notificationId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Success - no return
  }
}

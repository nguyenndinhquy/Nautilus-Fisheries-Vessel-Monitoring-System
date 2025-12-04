import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';
import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository repository;
  List<NotificationModel> _currentNotifications = [];
  String? _userId;

  NotificationCubit({required this.repository}) : super(NotificationInitial());

  /// Load all notifications for a user
  Future<void> loadNotifications(String userId, {bool useMock = true}) async {
    emit(NotificationLoading());
    try {
      final notifications = useMock
          ? await repository.getMockNotifications(userId)
          : await repository.getNotifications(userId);

      if (isClosed) return;

      _currentNotifications = notifications;
      _userId = userId;

      final unreadCount = notifications.where((n) => !n.isRead).length;

      emit(
        NotificationLoaded(
          notifications: notifications,
          unreadCount: unreadCount,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(NotificationError(message: e.toString()));
    }
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId, {bool useMock = true}) async {
    try {
      final notification = _currentNotifications.firstWhere(
        (n) => n.id == notificationId,
      );

      if (useMock) {
        await repository.markMockAsRead(notificationId, notification);
      } else {
        await repository.markAsRead(notificationId);
      }

      if (isClosed) return;

      // Update local state
      _currentNotifications = _currentNotifications.map((n) {
        return n.id == notificationId ? n.copyWith(isRead: true) : n;
      }).toList();

      final unreadCount = _currentNotifications.where((n) => !n.isRead).length;

      emit(
        NotificationLoaded(
          notifications: _currentNotifications,
          unreadCount: unreadCount,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(NotificationError(message: e.toString()));
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead({bool useMock = true}) async {
    if (_userId == null) return;

    try {
      if (useMock) {
        await repository.markAllMockAsRead(_userId!);
      } else {
        await repository.markAllAsRead(_userId!);
      }

      if (isClosed) return;

      // Update local state
      _currentNotifications = _currentNotifications
          .map((n) => n.copyWith(isRead: true))
          .toList();

      emit(
        NotificationLoaded(
          notifications: _currentNotifications,
          unreadCount: 0,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(NotificationError(message: e.toString()));
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(
    String notificationId, {
    bool useMock = true,
  }) async {
    try {
      if (useMock) {
        await repository.deleteMockNotification(notificationId);
      } else {
        await repository.deleteNotification(notificationId);
      }

      if (isClosed) return;

      // Update local state
      _currentNotifications = _currentNotifications
          .where((n) => n.id != notificationId)
          .toList();

      final unreadCount = _currentNotifications.where((n) => !n.isRead).length;

      emit(
        NotificationLoaded(
          notifications: _currentNotifications,
          unreadCount: unreadCount,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(NotificationError(message: e.toString()));
    }
  }

  /// Group notifications by date
  Map<DateTime, List<NotificationModel>> groupNotificationsByDate() {
    final Map<DateTime, List<NotificationModel>> grouped = {};

    for (final notification in _currentNotifications) {
      final date = DateTime(
        notification.createdAt.year,
        notification.createdAt.month,
        notification.createdAt.day,
      );

      if (grouped[date] == null) {
        grouped[date] = [];
      }
      grouped[date]!.add(notification);
    }

    return grouped;
  }
}

import 'package:flutter/foundation.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final String targetRole; // 'Customer' or 'Shopkeeper'
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.targetRole,
    this.isRead = false,
  });
}

class NotificationService extends ChangeNotifier {
  final List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  List<AppNotification> getNotificationsForRole(String role) {
    return _notifications.where((n) => n.targetRole == role).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  int getUnreadCountForRole(String role) {
    return _notifications
        .where((n) => n.targetRole == role && !n.isRead)
        .length;
  }

  void addNotification({
    required String title,
    required String message,
    required String targetRole,
  }) {
    final newNotification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
      targetRole: targetRole,
    );
    _notifications.add(newNotification);
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsReadForRole(String role) {
    for (var n in _notifications) {
      if (n.targetRole == role && !n.isRead) {
        n.isRead = true;
      }
    }
    notifyListeners();
  }

  void clearNotificationsForRole(String role) {
    _notifications.removeWhere((n) => n.targetRole == role);
    notifyListeners();
  }
}

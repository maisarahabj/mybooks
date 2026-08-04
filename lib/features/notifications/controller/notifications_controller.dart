import 'package:flutter/foundation.dart';

import '../model/app_notification_model.dart';

class NotificationsController extends ChangeNotifier {
  final List<AppNotificationModel> _notifications = [];

  List<AppNotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  void replaceNotifications(List<AppNotificationModel> value) {
    _notifications
      ..clear()
      ..addAll(value);
    notifyListeners();
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere(
      (notification) =>
          notification.notificationId == notificationId,
    );

    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();

    // TODO: Send the read-state update to the REST API.
  }
}

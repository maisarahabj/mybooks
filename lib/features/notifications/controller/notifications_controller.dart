import 'package:flutter/foundation.dart';

import '../model/app_notification_model.dart';

class NotificationsController extends ChangeNotifier {
  final List<AppNotificationModel> notifications = [];

  void markAsRead(String notificationId) {
    // TODO: Replace the matching immutable model and update the API.
    notifyListeners();
  }
}

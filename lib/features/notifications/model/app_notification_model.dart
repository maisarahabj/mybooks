import '../../../core/utils/json_parsers.dart';

class AppNotificationModel {
  const AppNotificationModel({
    required this.notificationId,
    required this.userId,
    this.loanId,
    required this.notificationType,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  final String notificationId;
  final String userId;
  final String? loanId;
  final String notificationType;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  AppNotificationModel copyWith({
    bool? isRead,
  }) {
    return AppNotificationModel(
      notificationId: notificationId,
      userId: userId,
      loanId: loanId,
      notificationType: notificationType,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      notificationId: JsonParsers.requiredString(
        json,
        'notification_id',
      ),
      userId: JsonParsers.requiredString(json, 'user_id'),
      loanId: JsonParsers.optionalString(json, 'loan_id'),
      notificationType: JsonParsers.requiredString(
        json,
        'notification_type',
      ),
      title: JsonParsers.requiredString(json, 'title'),
      message: JsonParsers.requiredString(json, 'message'),
      isRead: JsonParsers.requiredBool(json, 'is_read'),
      createdAt: JsonParsers.requiredDateTime(json, 'created_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'user_id': userId,
      'loan_id': loanId,
      'notification_type': notificationType,
      'title': title,
      'message': message,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

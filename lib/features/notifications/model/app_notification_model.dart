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

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      notificationId: json['notification_id'].toString(),
      userId: json['user_id'].toString(),
      loanId: json['loan_id']?.toString(),
      notificationType: json['notification_type'].toString(),
      title: json['title'].toString(),
      message: json['message'].toString(),
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: DateTime.parse(json['created_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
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

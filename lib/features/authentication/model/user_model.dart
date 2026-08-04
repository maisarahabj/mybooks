import '../../../core/utils/json_parsers.dart';

class UserModel {
  const UserModel({
    required this.userId,
    required this.studentId,
    required this.fullName,
    required this.email,
    required this.accountStatus,
    required this.profileImagePath,
    required this.createdAt,
  });

  static const String activeStatus = 'active';

  final String userId;
  final String studentId;
  final String fullName;
  final String email;
  final String accountStatus;
  final String profileImagePath;
  final DateTime createdAt;

  bool get isActive => accountStatus == activeStatus;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: JsonParsers.requiredString(json, 'user_id'),
      studentId: JsonParsers.requiredString(json, 'student_id'),
      fullName: JsonParsers.requiredString(json, 'full_name'),
      email: JsonParsers.requiredString(json, 'email'),
      accountStatus: JsonParsers.requiredString(json, 'account_status'),
      profileImagePath: JsonParsers.requiredString(
        json,
        'profile_image_path',
      ),
      createdAt: JsonParsers.requiredDateTime(json, 'created_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'student_id': studentId,
      'full_name': fullName,
      'email': email,
      'account_status': accountStatus,
      'profile_image_path': profileImagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

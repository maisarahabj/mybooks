import '../../../core/utils/json_parsers.dart';

class AppUserStatus {
  AppUserStatus._();

  static const String active = 'active';
  static const String inactive = 'inactive';
  static const String suspended = 'suspended';

  static const Set<String> supportedValues = {active, inactive, suspended};
}

/// Represents the authenticated APP_USER record returned by the REST API.
///
/// Password is intentionally excluded. The backend should validate the
/// password during sign-in and must never return it in a user/profile response.
class AppUserModel {
  const AppUserModel({
    required this.userId,
    required this.studentId,
    required this.fullName,
    required this.email,
    required this.accountStatus,
    this.profileImagePath,
    required this.createdAt,
  });

  final String userId;
  final String studentId;
  final String fullName;
  final String email;
  final String accountStatus;
  final String? profileImagePath;
  final DateTime createdAt;

  bool get isActive => accountStatus == AppUserStatus.active;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AppUserModel copyWith({
    String? userId,
    String? studentId,
    String? fullName,
    String? email,
    String? accountStatus,
    String? profileImagePath,
    bool removeProfileImage = false,
    DateTime? createdAt,
  }) {
    return AppUserModel(
      userId: userId ?? this.userId,
      studentId: studentId ?? this.studentId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      accountStatus: accountStatus ?? this.accountStatus,
      profileImagePath: removeProfileImage
          ? null
          : profileImagePath ?? this.profileImagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    final accountStatus = JsonParsers.requiredString(json, 'account_status');

    if (!AppUserStatus.supportedValues.contains(accountStatus)) {
      throw FormatException('Unsupported account_status: $accountStatus');
    }

    return AppUserModel(
      userId: JsonParsers.requiredString(json, 'user_id'),
      studentId: JsonParsers.requiredString(json, 'student_id'),
      fullName: JsonParsers.requiredString(json, 'full_name'),
      email: JsonParsers.requiredString(json, 'email'),
      accountStatus: accountStatus,
      profileImagePath: JsonParsers.optionalString(json, 'profile_image_path'),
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

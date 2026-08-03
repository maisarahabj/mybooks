class AppUserModel {
  const AppUserModel({
    required this.userId,
    required this.studentId,
    required this.fullName,
    required this.email,
    required this.accountStatus,
    required this.profileImagePath,
    required this.createdAt,
  });

  final String userId;
  final String studentId;
  final String fullName;
  final String email;
  final String accountStatus;
  final String profileImagePath;
  final DateTime createdAt;

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      userId: json['user_id'].toString(),
      studentId: json['student_id'].toString(),
      fullName: json['full_name'].toString(),
      email: json['email'].toString(),
      accountStatus: json['account_status'].toString(),
      profileImagePath: json['profile_image_path'].toString(),
      createdAt: DateTime.parse(json['created_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'student_id': studentId,
    'full_name': fullName,
    'email': email,
    'account_status': accountStatus,
    'profile_image_path': profileImagePath,
    'created_at': createdAt.toIso8601String(),
  };
}

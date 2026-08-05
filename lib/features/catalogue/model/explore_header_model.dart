class ExploreHeaderModel {
  const ExploreHeaderModel({
    required this.userId,
    required this.fullName,
    required this.studentId,
    required this.booksBorrowed,
    required this.booksSaved,
    this.profileImagePath,
  });

  final String userId;
  final String fullName;
  final String studentId;
  final int booksBorrowed;
  final int booksSaved;
  final String? profileImagePath;

  factory ExploreHeaderModel.fromJson(Map<String, dynamic> json) {
    return ExploreHeaderModel(
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      studentId: json['student_id'] as String,
      booksBorrowed: (json['books_borrowed'] as num).toInt(),
      booksSaved: (json['books_saved'] as num).toInt(),
      profileImagePath: json['profile_image_path'] as String?,
    );
  }
}

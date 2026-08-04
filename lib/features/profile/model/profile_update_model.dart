/// Request model containing only the APP_USER fields that a student may edit.
///
/// The user ID, student ID, account status, creation date and password are not
/// editable from the normal profile screen.
class ProfileUpdateModel {
  const ProfileUpdateModel({
    required this.fullName,
    required this.email,
    this.profileImagePath,
  });

  final String fullName;
  final String email;
  final String? profileImagePath;

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName.trim(),
      'email': email.trim(),
      'profile_image_path': profileImagePath,
    };
  }
}

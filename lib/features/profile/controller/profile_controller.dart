import 'package:flutter/foundation.dart';

import '../../authentication/model/app_user_model.dart';
import '../model/profile_update_model.dart';

class ProfileController extends ChangeNotifier {
  AppUserModel? _profile;
  bool _isEditing = false;
  bool _isSaving = false;
  String? _errorMessage;

  AppUserModel? get profile => _profile;
  bool get isEditing => _isEditing;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool get hasProfile => _profile != null;

  /// Loads the already authenticated APP_USER into the profile feature.
  /// This avoids creating a second duplicate model for the same database row.
  void initialise(AppUserModel authenticatedUser) {
    _profile = authenticatedUser;
    _isEditing = false;
    _isSaving = false;
    _errorMessage = null;
    notifyListeners();
  }

  void startEditing() {
    if (_profile == null) {
      _errorMessage = 'No profile has been loaded.';
      notifyListeners();
      return;
    }

    _isEditing = true;
    _errorMessage = null;
    notifyListeners();
  }

  void cancelEditing() {
    _isEditing = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Applies an update locally.
  ///
  /// Replace this with a PATCH/PUT API call after the REST API is implemented.
  void applyLocalUpdate(ProfileUpdateModel update) {
    final current = _profile;
    if (current == null) {
      _errorMessage = 'No profile has been loaded.';
      notifyListeners();
      return;
    }

    _profile = current.copyWith(
      fullName: update.fullName.trim(),
      email: update.email.trim(),
      profileImagePath: update.profileImagePath,
    );
    _isEditing = false;
    _errorMessage = null;
    notifyListeners();
  }

  void clear() {
    _profile = null;
    _isEditing = false;
    _isSaving = false;
    _errorMessage = null;
    notifyListeners();
  }
}

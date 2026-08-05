import '../../features/authentication/model/app_user_model.dart';

class UserSession {
  UserSession._();

  static final UserSession instance = UserSession._();

  AppUserModel? currentUser;

  bool get isSignedIn => currentUser != null;

  void setUser(AppUserModel user) {
    currentUser = user;
  }

  void clear() {
    currentUser = null;
  }
}

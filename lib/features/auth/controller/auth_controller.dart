import 'package:flutter/foundation.dart';

import '../model/app_user_model.dart';

class AuthController extends ChangeNotifier {
  AppUserModel? currentUser;
  bool isLoading = false;
  String? errorMessage;

  Future<void> signIn({required String email, required String password}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // TODO: Call the authentication endpoint through ApiClient.
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

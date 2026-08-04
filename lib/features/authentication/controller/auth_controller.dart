import 'package:flutter/foundation.dart';

import '../model/user_model.dart';

class AuthController extends ChangeNotifier {
  UserModel? currentUser;
  bool isLoading = false;
  String? errorMessage;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // TODO: Send credentials to the REST API.
      //
      // Passwords must not be stored inside UserModel or returned by the
      // user endpoint. The API should validate the password securely and
      // return the authenticated USER record.
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

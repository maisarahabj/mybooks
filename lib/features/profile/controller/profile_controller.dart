import 'package:flutter/foundation.dart';

class ProfileController extends ChangeNotifier {
  bool isEditing = false;

  void setEditing(bool value) {
    isEditing = value;
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';

import '../model/physical_copy_model.dart';

class BorrowingController extends ChangeNotifier {
  PhysicalCopyModel? scannedCopy;
  bool isProcessing = false;
  String? message;

  void setScannedCopy(PhysicalCopyModel copy) {
    scannedCopy = copy;
    notifyListeners();
  }

  Future<void> confirmBorrowing() async {
    isProcessing = true;
    message = null;
    notifyListeners();

    try {
      // TODO: Send a POST request to create a loan.
      message = 'Borrowing request completed.';
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }
}

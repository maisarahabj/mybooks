import 'package:flutter/foundation.dart';

import '../../catalogue/model/physical_copy_model.dart';

class BorrowingController extends ChangeNotifier {
  PhysicalCopyModel? scannedCopy;
  bool isProcessing = false;
  String? message;

  void setScannedCopy(PhysicalCopyModel copy) {
    scannedCopy = copy;
    message = copy.isAvailable
        ? null
        : 'This physical copy is not available for borrowing.';
    notifyListeners();
  }

  Future<void> confirmBorrowing() async {
    final copy = scannedCopy;

    if (copy == null) {
      message = 'Scan a physical copy before borrowing.';
      notifyListeners();
      return;
    }

    if (!copy.isAvailable) {
      message = 'This physical copy is not available for borrowing.';
      notifyListeners();
      return;
    }

    isProcessing = true;
    message = null;
    notifyListeners();

    try {
      // TODO: POST a new LOAN record through the REST API.
      // The request must use copy.physicalCopyId, not bookId or ISBN.
      message = 'Borrowing request completed.';
    } catch (error) {
      message = error.toString();
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }
}

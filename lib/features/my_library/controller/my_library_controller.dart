import 'package:flutter/foundation.dart';

import '../model/fine_model.dart';
import '../model/loan_model.dart';
import '../model/reading_progress_model.dart';

class MyLibraryController extends ChangeNotifier {
  final List<LoanModel> loans = [];
  final List<FineModel> fines = [];
  final List<ReadingProgressModel> readingProgress = [];

  void replaceLoans(List<LoanModel> value) {
    loans
      ..clear()
      ..addAll(value);
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';

import '../model/fine_model.dart';
import '../model/loan_model.dart';
import '../model/reading_progress_model.dart';

class MyLibraryController extends ChangeNotifier {
  final List<LoanModel> _loans = [];
  final List<FineModel> _fines = [];
  final List<ReadingProgressModel> _readingProgress = [];

  List<LoanModel> get loans => List.unmodifiable(_loans);
  List<FineModel> get fines => List.unmodifiable(_fines);
  List<ReadingProgressModel> get readingProgress =>
      List.unmodifiable(_readingProgress);

  List<LoanModel> get activeLoans =>
      _loans.where((loan) => !loan.isReturned).toList(growable: false);

  List<LoanModel> get loanHistory =>
      _loans.where((loan) => loan.isReturned).toList(growable: false);

  void replaceLoans(List<LoanModel> value) {
    _loans
      ..clear()
      ..addAll(value);
    notifyListeners();
  }

  void replaceFines(List<FineModel> value) {
    _fines
      ..clear()
      ..addAll(value);
    notifyListeners();
  }

  void replaceReadingProgress(List<ReadingProgressModel> value) {
    _readingProgress
      ..clear()
      ..addAll(value);
    notifyListeners();
  }
}

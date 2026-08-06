import 'package:flutter/foundation.dart';

import '../../../core/services/api_client.dart';
import '../model/my_library_data_model.dart';

enum BorrowingFilter { all, physical, digital }

class MyLibraryController extends ChangeNotifier {
  MyLibraryController({
    required this.userId,
    ApiClient? apiClient,
  }) : _apiClient = apiClient ?? ApiClient.instance;

  final String userId;
  final ApiClient _apiClient;

  MyLibraryDataModel? _data;
  bool _isLoading = false;
  String? _errorMessage;

  bool _activeFinesExpanded = false;
  bool _currentlyBorrowingExpanded = true;
  bool _historyExpanded = false;
  BorrowingFilter _filter = BorrowingFilter.all;

  MyLibraryDataModel? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get activeFinesExpanded => _activeFinesExpanded;
  bool get currentlyBorrowingExpanded => _currentlyBorrowingExpanded;
  bool get historyExpanded => _historyExpanded;
  BorrowingFilter get filter => _filter;

  MyLibrarySummary get summary =>
      _data?.summary ??
      const MyLibrarySummary(
        currentLoans: 0,
        dueSoon: 0,
        unpaidFine: 0,
      );

  List<MyLibraryFineItem> get pendingFines =>
      (_data?.fines ?? const <MyLibraryFineItem>[])
          .where((MyLibraryFineItem fine) => fine.isPending)
          .toList(growable: false);

  List<MyLibraryLoanItem> get currentLoans {
    final List<MyLibraryLoanItem> current =
        (_data?.loans ?? const <MyLibraryLoanItem>[])
            .where((MyLibraryLoanItem loan) => !loan.isReturned)
            .toList(growable: false);

    switch (_filter) {
      case BorrowingFilter.physical:
        return current
            .where((MyLibraryLoanItem loan) => loan.isPhysical)
            .toList(growable: false);
      case BorrowingFilter.digital:
        return current
            .where((MyLibraryLoanItem loan) => loan.isDigital)
            .toList(growable: false);
      case BorrowingFilter.all:
        return current;
    }
  }

  List<MyLibraryLoanItem> get loanHistory =>
      (_data?.loans ?? const <MyLibraryLoanItem>[])
          .where((MyLibraryLoanItem loan) => loan.isReturned)
          .toList(growable: false);

  Future<void> loadMyLibrary() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String encodedUserId = Uri.encodeComponent(userId);
      final Map<String, dynamic> json = await _apiClient.getJson(
        '/users/$encodedUserId/my-library',
      );
      _data = MyLibraryDataModel.fromJson(json);
    } catch (error) {
      _errorMessage = error is ApiException
          ? error.message
          : error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleActiveFines() {
    _activeFinesExpanded = !_activeFinesExpanded;
    notifyListeners();
  }

  void toggleCurrentlyBorrowing() {
    _currentlyBorrowingExpanded = !_currentlyBorrowingExpanded;
    notifyListeners();
  }

  void toggleHistory() {
    _historyExpanded = !_historyExpanded;
    notifyListeners();
  }

  void setFilter(BorrowingFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }
}

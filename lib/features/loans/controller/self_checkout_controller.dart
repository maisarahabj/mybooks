import 'package:flutter/foundation.dart';

import '../../../core/services/api_client.dart';
import '../../catalogue/model/book_details_model.dart';
import '../../catalogue/model/physical_copy_model.dart';
import '../model/loan_model.dart';

enum SelfCheckoutScanOutcome {
  ready,
  alreadyBorrowed,
  failed,
}

class SelfCheckoutController extends ChangeNotifier {
  SelfCheckoutController({
    required this.details,
    required this.userId,
    ApiClient? apiClient,
  }) : _apiClient = apiClient ?? ApiClient.instance;

  final BookDetailsModel details;
  final String? userId;
  final ApiClient _apiClient;

  PhysicalCopyModel? _scannedCopy;
  LoanModel? _existingLoan;
  LoanModel? _createdLoan;

  bool _isScanning = false;
  bool _isConfirming = false;
  String? _errorMessage;

  PhysicalCopyModel? get scannedCopy => _scannedCopy;
  LoanModel? get existingLoan => _existingLoan;
  LoanModel? get createdLoan => _createdLoan;
  bool get isScanning => _isScanning;
  bool get isConfirming => _isConfirming;
  String? get errorMessage => _errorMessage;

  String get displayedQrCode =>
      _scannedCopy?.qrCode ?? 'Tap the flashlight to simulate a scan';

  Future<SelfCheckoutScanOutcome> simulateScan() async {
    final String? currentUserId = userId;

    if (currentUserId == null || currentUserId.trim().isEmpty) {
      _errorMessage = 'No signed-in user was found.';
      notifyListeners();
      return SelfCheckoutScanOutcome.failed;
    }

    if (_isScanning) {
      return SelfCheckoutScanOutcome.failed;
    }

    _isScanning = true;
    _errorMessage = null;
    _existingLoan = null;
    notifyListeners();

    try {
      final Map<String, dynamic> json = await _apiClient.postJson(
        '/loans/physical/prepare',
        body: <String, dynamic>{
          'user_id': currentUserId,
          'book_id': details.book.bookId,
        },
      );

      final String status = json['status']?.toString().trim() ?? '';

      if (status == 'already_borrowed') {
        final Object? rawLoan = json['active_loan'];

        if (rawLoan is! Map) {
          throw const ApiException(
            'The API did not return the existing loan details.',
          );
        }

        _existingLoan = LoanModel.fromJson(
          Map<String, dynamic>.from(rawLoan),
        );
        _scannedCopy = null;
        return SelfCheckoutScanOutcome.alreadyBorrowed;
      }

      if (status != 'ready') {
        throw const ApiException('The scanner returned an unknown result.');
      }

      final Object? rawCopy = json['physical_copy'];
      if (rawCopy is! Map) {
        throw const ApiException(
          'The API did not return a physical-copy record.',
        );
      }

      _scannedCopy = PhysicalCopyModel.fromJson(
        Map<String, dynamic>.from(rawCopy),
      );
      return SelfCheckoutScanOutcome.ready;
    } catch (error) {
      _errorMessage = _readableError(error);
      return SelfCheckoutScanOutcome.failed;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<bool> confirmBorrowing() async {
    final String? currentUserId = userId;
    final PhysicalCopyModel? copy = _scannedCopy;

    if (currentUserId == null || currentUserId.trim().isEmpty) {
      _errorMessage = 'No signed-in user was found.';
      notifyListeners();
      return false;
    }

    if (copy == null) {
      _errorMessage = 'Scan a physical copy before confirming.';
      notifyListeners();
      return false;
    }

    if (_isConfirming) {
      return false;
    }

    _isConfirming = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> json = await _apiClient.postJson(
        '/loans/physical',
        body: <String, dynamic>{
          'user_id': currentUserId,
          'physical_copy_id': copy.physicalCopyId,
        },
      );

      final Object? rawLoan = json['loan'];
      if (rawLoan is! Map) {
        throw const ApiException(
          'The API did not return the new loan record.',
        );
      }

      _createdLoan = LoanModel.fromJson(
        Map<String, dynamic>.from(rawLoan),
      );
      return true;
    } catch (error) {
      _errorMessage = _readableError(error);
      return false;
    } finally {
      _isConfirming = false;
      notifyListeners();
    }
  }

  String _readableError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}

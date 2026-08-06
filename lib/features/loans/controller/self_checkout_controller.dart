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
    BookDetailsModel? details,
    required this.userId,
    ApiClient? apiClient,
  }) : _details = details,
       _apiClient = apiClient ?? ApiClient.instance;

  /// Dummy QR used only when the scanner is opened directly from the
  /// bottom-navigation QR button.
  ///
  /// In a production build, a camera plugin would supply this value.
  static const String navigationDummyQrCode = 'MYBOOKS:CP042-01';

  final String? userId;
  final ApiClient _apiClient;

  BookDetailsModel? _details;
  PhysicalCopyModel? _scannedCopy;
  LoanModel? _existingLoan;
  LoanModel? _createdLoan;

  bool _isScanning = false;
  bool _isConfirming = false;
  String? _errorMessage;

  BookDetailsModel? get details => _details;
  PhysicalCopyModel? get scannedCopy => _scannedCopy;
  LoanModel? get existingLoan => _existingLoan;
  LoanModel? get createdLoan => _createdLoan;
  bool get isScanning => _isScanning;
  bool get isConfirming => _isConfirming;
  String? get errorMessage => _errorMessage;

  bool get wasOpenedWithBook => _details != null;

  String get displayedIsbn =>
      _details?.book.isbn ?? 'Tap the flashlight to identify the book';

  String get displayedQrCode =>
      _scannedCopy?.qrCode ??
      (wasOpenedWithBook
          ? 'Tap the flashlight to simulate a scan'
          : navigationDummyQrCode);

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
    _createdLoan = null;
    notifyListeners();

    try {
      if (_details == null) {
        return await _scanDummyPhysicalCopy(currentUserId);
      }

      return await _prepareSelectedBook(currentUserId);
    } catch (error) {
      _errorMessage = _readableError(error);
      return SelfCheckoutScanOutcome.failed;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<SelfCheckoutScanOutcome> _prepareSelectedBook(
    String currentUserId,
  ) async {
    final BookDetailsModel currentDetails = _details!;

    final Map<String, dynamic> json = await _apiClient.postJson(
      '/loans/physical/prepare',
      body: <String, dynamic>{
        'user_id': currentUserId,
        'book_id': currentDetails.book.bookId,
      },
    );

    return _readScanResponse(
      json,
      currentUserId: currentUserId,
      loadDetailsFromBookId: false,
    );
  }

  Future<SelfCheckoutScanOutcome> _scanDummyPhysicalCopy(
    String currentUserId,
  ) async {
    final Map<String, dynamic> json = await _apiClient.postJson(
      '/loans/physical/scan',
      body: <String, dynamic>{
        'user_id': currentUserId,
        'qr_code': navigationDummyQrCode,
      },
    );

    return _readScanResponse(
      json,
      currentUserId: currentUserId,
      loadDetailsFromBookId: true,
    );
  }

  Future<SelfCheckoutScanOutcome> _readScanResponse(
    Map<String, dynamic> json, {
    required String currentUserId,
    required bool loadDetailsFromBookId,
  }) async {
    final String status = json['status']?.toString().trim() ?? '';

    final Object? rawCopy = json['physical_copy'];
    if (rawCopy is Map) {
      _scannedCopy = PhysicalCopyModel.fromJson(
        Map<String, dynamic>.from(rawCopy),
      );
    }

    if (loadDetailsFromBookId) {
      final String bookId =
          _scannedCopy?.bookId ?? json['book_id']?.toString().trim() ?? '';

      if (bookId.isEmpty) {
        throw const ApiException(
          'The scanned QR response did not identify a book.',
        );
      }

      await _loadBookDetails(
        bookId: bookId,
        userId: currentUserId,
      );
    }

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

      return SelfCheckoutScanOutcome.alreadyBorrowed;
    }

    if (status != 'ready') {
      throw const ApiException('The scanner returned an unknown result.');
    }

    if (_scannedCopy == null) {
      throw const ApiException(
        'The API did not return a physical-copy record.',
      );
    }

    return SelfCheckoutScanOutcome.ready;
  }

  Future<void> _loadBookDetails({
    required String bookId,
    required String userId,
  }) async {
    final String encodedBookId = Uri.encodeComponent(bookId);
    final String encodedUserId = Uri.encodeQueryComponent(userId);

    final Map<String, dynamic> json = await _apiClient.getJson(
      '/books/$encodedBookId/details?userId=$encodedUserId',
    );

    _details = BookDetailsModel.fromJson(json);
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

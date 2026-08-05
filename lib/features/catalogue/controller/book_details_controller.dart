import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/api_client.dart';
import '../model/book_details_model.dart';
import '../model/book_model.dart';

class BookDetailsController extends ChangeNotifier {
  BookDetailsController({
    required BookModel initialBook,
    required String? userId,
    ApiClient? apiClient,
  }) : _initialBook = initialBook,
       _userId = userId,
       _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;
  final BookModel _initialBook;
  final String? _userId;

  BookDetailsModel? _details;
  final List<BookModel> _searchResults = <BookModel>[];

  bool _isLoading = false;
  bool _isSearching = false;
  bool _isUpdatingSaved = false;
  String? _errorMessage;
  String? _saveErrorMessage;
  Timer? _searchDebounce;

  BookDetailsModel get details =>
      _details ?? BookDetailsModel(book: _initialBook);

  List<BookModel> get searchResults =>
      List<BookModel>.unmodifiable(_searchResults);

  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get isUpdatingSaved => _isUpdatingSaved;
  String? get errorMessage => _errorMessage;
  String? get saveErrorMessage => _saveErrorMessage;

  Future<void> loadDetails() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String encodedBookId = Uri.encodeComponent(_initialBook.bookId);
      final String endpoint = _userId == null || _userId!.isEmpty
          ? '/books/$encodedBookId/details'
          : '/books/$encodedBookId/details?userId=${Uri.encodeQueryComponent(_userId!)}';

      final Map<String, dynamic> json = await _apiClient.getJson(endpoint);
      _details = BookDetailsModel.fromJson(json);
    } catch (error) {
      _errorMessage = _readableError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleSaved() async {
    final String? userId = _userId;

    if (userId == null || userId.isEmpty) {
      _saveErrorMessage = 'No signed-in user was found.';
      notifyListeners();
      return false;
    }

    if (_isUpdatingSaved) return false;

    _isUpdatingSaved = true;
    _saveErrorMessage = null;
    notifyListeners();

    final bool wasSaved = details.isSaved;

    try {
      final String encodedUserId = Uri.encodeComponent(userId);
      final String encodedBookId = Uri.encodeComponent(details.book.bookId);

      if (wasSaved) {
        await _apiClient.deleteJson(
          '/users/$encodedUserId/saved-books/$encodedBookId',
        );
      } else {
        await _apiClient.postJson(
          '/users/$encodedUserId/saved-books',
          body: <String, dynamic>{'book_id': details.book.bookId},
        );
      }

      _details = details.copyWith(isSaved: !wasSaved);
      return true;
    } catch (error) {
      _saveErrorMessage = _readableError(error);
      return false;
    } finally {
      _isUpdatingSaved = false;
      notifyListeners();
    }
  }

  void search(String rawQuery) {
    final String query = rawQuery.trim();
    _searchDebounce?.cancel();

    if (query.length < 2) {
      _isSearching = false;
      _searchResults.clear();
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    _searchDebounce = Timer(
      const Duration(milliseconds: 280),
      () => _runSearch(query),
    );
  }

  Future<void> _runSearch(String query) async {
    try {
      final Map<String, dynamic> json = await _apiClient.getJson(
        '/books/search?q=${Uri.encodeQueryComponent(query)}',
      );

      final Object? rawBooks = json['books'];
      if (rawBooks is! List) {
        throw const ApiException(
          'The search response did not contain a valid books list.',
        );
      }

      _searchResults
        ..clear()
        ..addAll(
          rawBooks.map(
            (Object? item) =>
                BookModel.fromJson(Map<String, dynamic>.from(item as Map)),
          ),
        );
    } catch (error) {
      debugPrint('Book search failed: $error');
      _searchResults.clear();
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void dismissSearchResults() {
    if (_searchResults.isEmpty && !_isSearching) return;

    _searchResults.clear();
    _isSearching = false;
    notifyListeners();
  }

  String _readableError(Object error) {
    if (error is ApiException) return error.message;
    return error.toString().replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}

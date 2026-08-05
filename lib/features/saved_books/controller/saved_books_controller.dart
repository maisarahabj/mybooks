import 'package:flutter/foundation.dart';

import '../../../core/services/api_client.dart';
import '../model/saved_book_model.dart';

class SavedBooksController extends ChangeNotifier {
  SavedBooksController({required this.userId, ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  final String userId;
  final ApiClient _apiClient;

  final List<SavedBookModel> _allSavedBooks = <SavedBookModel>[];
  final List<SavedBookModel> _visibleSavedBooks = <SavedBookModel>[];
  final Set<String> _updatingBookIds = <String>{};

  bool _isLoading = false;
  String _query = '';
  String? _errorMessage;
  String? _actionErrorMessage;

  List<SavedBookModel> get savedBooks =>
      List<SavedBookModel>.unmodifiable(_visibleSavedBooks);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;

  bool isUpdating(String bookId) => _updatingBookIds.contains(bookId);

  Future<void> loadSavedBooks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String encodedUserId = Uri.encodeComponent(userId);
      final Map<String, dynamic> json = await _apiClient.getJson(
        '/users/$encodedUserId/saved-books',
      );

      final Object? rawSavedBooks = json['saved_books'];
      if (rawSavedBooks is! List) {
        throw const ApiException(
          'The server did not return a valid saved-books list.',
        );
      }

      final List<SavedBookModel> parsed = rawSavedBooks
          .map(
            (Object? item) =>
                SavedBookModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false);

      _allSavedBooks
        ..clear()
        ..addAll(parsed);

      _applySearch(notify: false);
    } catch (error) {
      _errorMessage = _readableError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void search(String rawQuery) {
    _query = rawQuery.trim().toLowerCase();
    _applySearch();
  }

  Future<SavedBookModel?> removeSavedBook(String bookId) async {
    if (_updatingBookIds.contains(bookId)) {
      return null;
    }

    final int originalIndex = _allSavedBooks.indexWhere(
      (SavedBookModel item) => item.bookId == bookId,
    );

    if (originalIndex == -1) {
      return null;
    }

    final SavedBookModel removedBook = _allSavedBooks[originalIndex];

    _updatingBookIds.add(bookId);
    _actionErrorMessage = null;
    notifyListeners();

    try {
      final String encodedUserId = Uri.encodeComponent(userId);
      final String encodedBookId = Uri.encodeComponent(bookId);

      await _apiClient.deleteJson(
        '/users/$encodedUserId/saved-books/$encodedBookId',
      );

      _allSavedBooks.removeWhere(
        (SavedBookModel item) => item.bookId == bookId,
      );
      _applySearch(notify: false);

      return removedBook;
    } catch (error) {
      _actionErrorMessage = _readableError(error);
      return null;
    } finally {
      _updatingBookIds.remove(bookId);
      notifyListeners();
    }
  }

  Future<bool> restoreSavedBook(SavedBookModel savedBook) async {
    final String bookId = savedBook.bookId;

    if (_updatingBookIds.contains(bookId)) {
      return false;
    }

    _updatingBookIds.add(bookId);
    _actionErrorMessage = null;
    notifyListeners();

    try {
      final String encodedUserId = Uri.encodeComponent(userId);

      await _apiClient.postJson(
        '/users/$encodedUserId/saved-books',
        body: <String, dynamic>{'book_id': bookId},
      );

      if (!_allSavedBooks.any((SavedBookModel item) => item.bookId == bookId)) {
        _allSavedBooks.insert(
          0,
          SavedBookModel(
            userId: savedBook.userId,
            savedAt: DateTime.now(),
            book: savedBook.book,
          ),
        );
      }

      _applySearch(notify: false);
      return true;
    } catch (error) {
      _actionErrorMessage = _readableError(error);
      return false;
    } finally {
      _updatingBookIds.remove(bookId);
      notifyListeners();
    }
  }

  void _applySearch({bool notify = true}) {
    final Iterable<SavedBookModel> filtered;

    if (_query.isEmpty) {
      filtered = _allSavedBooks;
    } else {
      filtered = _allSavedBooks.where((SavedBookModel item) {
        final book = item.book;

        return book.title.toLowerCase().contains(_query) ||
            book.author.toLowerCase().contains(_query) ||
            book.isbn.toLowerCase().contains(_query) ||
            book.publisher.toLowerCase().contains(_query);
      });
    }

    _visibleSavedBooks
      ..clear()
      ..addAll(filtered);

    if (notify) {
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

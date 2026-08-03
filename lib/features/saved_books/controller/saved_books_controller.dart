import 'package:flutter/foundation.dart';

import '../model/saved_book_model.dart';

class SavedBooksController extends ChangeNotifier {
  final List<SavedBookModel> _savedBooks = [];

  List<SavedBookModel> get savedBooks => List.unmodifiable(_savedBooks);

  void add(SavedBookModel savedBook) {
    final alreadySaved = _savedBooks.any(
      (item) =>
          item.userId == savedBook.userId && item.bookId == savedBook.bookId,
    );
    if (!alreadySaved) {
      _savedBooks.add(savedBook);
      notifyListeners();
    }
  }
}

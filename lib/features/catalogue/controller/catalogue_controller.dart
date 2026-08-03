import 'package:flutter/foundation.dart';

import '../model/book_model.dart';

class CatalogueController extends ChangeNotifier {
  final List<BookModel> _books = [];
  String _searchQuery = '';

  List<BookModel> get books {
    if (_searchQuery.isEmpty) return List.unmodifiable(_books);
    final query = _searchQuery.toLowerCase();
    return _books
        .where(
          (book) =>
              book.title.toLowerCase().contains(query) ||
              book.author.toLowerCase().contains(query) ||
              book.isbn.contains(query),
        )
        .toList(growable: false);
  }

  void setBooks(List<BookModel> value) {
    _books
      ..clear()
      ..addAll(value);
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }
}

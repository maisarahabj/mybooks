import 'package:flutter/foundation.dart';

import '../model/book_model.dart';

class BookDetailsController extends ChangeNotifier {
  BookModel? selectedBook;

  void selectBook(BookModel book) {
    selectedBook = book;
    notifyListeners();
  }
}

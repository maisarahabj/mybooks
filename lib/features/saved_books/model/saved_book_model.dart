import '../../../core/utils/json_parsers.dart';
import '../../catalogue/model/book_model.dart';

class SavedBookModel {
  const SavedBookModel({
    required this.userId,
    required this.savedAt,
    required this.book,
  });

  final String userId;
  final DateTime savedAt;
  final BookModel book;

  String get bookId => book.bookId;

  factory SavedBookModel.fromJson(Map<String, dynamic> json) {
    return SavedBookModel(
      userId: JsonParsers.requiredString(json, 'user_id'),
      savedAt: JsonParsers.requiredDateTime(json, 'saved_at'),
      book: BookModel.fromJson(json),
    );
  }
}

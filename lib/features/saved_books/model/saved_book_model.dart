import '../../../core/utils/json_parsers.dart';

class SavedBookModel {
  const SavedBookModel({
    required this.userId,
    required this.bookId,
    required this.savedAt,
  });

  final String userId;
  final String bookId;
  final DateTime savedAt;

  String get compositeKey => '$userId:$bookId';

  factory SavedBookModel.fromJson(Map<String, dynamic> json) {
    return SavedBookModel(
      userId: JsonParsers.requiredString(json, 'user_id'),
      bookId: JsonParsers.requiredString(json, 'book_id'),
      savedAt: JsonParsers.requiredDateTime(json, 'saved_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'book_id': bookId,
      'saved_at': savedAt.toIso8601String(),
    };
  }
}

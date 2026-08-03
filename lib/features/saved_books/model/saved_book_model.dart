class SavedBookModel {
  const SavedBookModel({
    required this.userId,
    required this.bookId,
    required this.savedAt,
  });

  final String userId;
  final String bookId;
  final DateTime savedAt;

  factory SavedBookModel.fromJson(Map<String, dynamic> json) {
    return SavedBookModel(
      userId: json['user_id'].toString(),
      bookId: json['book_id'].toString(),
      savedAt: DateTime.parse(json['saved_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'book_id': bookId,
    'saved_at': savedAt.toIso8601String(),
  };
}

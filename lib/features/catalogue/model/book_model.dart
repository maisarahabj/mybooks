import '../../../core/utils/json_parsers.dart';

class BookModel {
  const BookModel({
    required this.bookId,
    required this.title,
    required this.author,
    required this.genre,
    required this.category,
    required this.isbn,
    required this.publisher,
    required this.publicationDate,
    required this.bindingType,
    required this.languageCode,
    required this.description,
    required this.averageRating,
    this.coverImagePath,
  }) : assert(
         averageRating >= 0 && averageRating <= 5,
         'averageRating must be between 0 and 5.',
       );

  final String bookId;
  final String title;
  final String author;
  final String genre;
  final String category;
  final String isbn;
  final String publisher;
  final DateTime publicationDate;
  final String bindingType;
  final String languageCode;
  final String description;
  final double averageRating;

  /// Nullable because some books may not have a downloaded cover.
  ///
  /// When null, empty, or pointing to a missing asset, the interface
  /// displays a dynamically generated title-based placeholder.
  final String? coverImagePath;

  List<String> get authors => author
      .split(';')
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList(growable: false);

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final double averageRating = JsonParsers.requiredDouble(
      json,
      'average_rating',
    );

    if (averageRating < 0 || averageRating > 5) {
      throw const FormatException('average_rating must be between 0 and 5.');
    }

    return BookModel(
      bookId: JsonParsers.requiredString(json, 'book_id'),
      title: JsonParsers.requiredString(json, 'title'),
      author: JsonParsers.requiredString(json, 'author'),
      genre: JsonParsers.requiredString(json, 'genre'),
      category: JsonParsers.requiredString(json, 'category'),
      isbn: JsonParsers.requiredString(json, 'isbn'),
      publisher: JsonParsers.requiredString(json, 'publisher'),
      publicationDate: JsonParsers.requiredDateTime(json, 'publication_date'),
      bindingType: JsonParsers.requiredString(json, 'binding_type'),
      languageCode: JsonParsers.requiredString(json, 'language_code'),
      description: JsonParsers.requiredString(json, 'description'),
      averageRating: averageRating,
      coverImagePath: _parseOptionalString(json['cover_image_path']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'title': title,
      'author': author,
      'genre': genre,
      'category': category,
      'isbn': isbn,
      'publisher': publisher,
      'publication_date': JsonParsers.toDateOnly(publicationDate),
      'binding_type': bindingType,
      'language_code': languageCode,
      'description': description,
      'average_rating': averageRating,
      'cover_image_path': coverImagePath,
    };
  }

  static String? _parseOptionalString(dynamic value) {
    if (value == null) {
      return null;
    }

    final String parsedValue = value.toString().trim();

    if (parsedValue.isEmpty) {
      return null;
    }

    return parsedValue;
  }
}

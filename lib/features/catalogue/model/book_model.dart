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
    required this.coverImagePath,
  });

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
  final String coverImagePath;

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      bookId: json['book_id'].toString(),
      title: json['title'].toString(),
      author: json['author'].toString(),
      genre: json['genre'].toString(),
      category: json['category'].toString(),
      isbn: json['isbn'].toString(),
      publisher: json['publisher'].toString(),
      publicationDate: DateTime.parse(json['publication_date'].toString()),
      bindingType: json['binding_type'].toString(),
      languageCode: json['language_code'].toString(),
      description: json['description'].toString(),
      averageRating: (json['average_rating'] as num).toDouble(),
      coverImagePath: json['cover_image_path'].toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'book_id': bookId,
    'title': title,
    'author': author,
    'genre': genre,
    'category': category,
    'isbn': isbn,
    'publisher': publisher,
    'publication_date': publicationDate.toIso8601String(),
    'binding_type': bindingType,
    'language_code': languageCode,
    'description': description,
    'average_rating': averageRating,
    'cover_image_path': coverImagePath,
  };
}

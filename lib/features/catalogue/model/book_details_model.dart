import '../../loans/model/loan_model.dart';
import 'book_model.dart';
import 'digital_resource_model.dart';
import 'inventory_summary_model.dart';
import 'shelf_model.dart';

/// Composite read model used by the Book Details page.
class BookDetailsModel {
  const BookDetailsModel({
    required this.book,
    this.inventory,
    this.shelf,
    this.digitalResource,
    this.isSaved = false,
    this.activeLoan,
  });

  final BookModel book;
  final InventorySummaryModel? inventory;
  final ShelfModel? shelf;
  final DigitalResourceModel? digitalResource;

  /// User-specific state returned when the request contains userId.
  final bool isSaved;

  /// The user's current active or overdue loan for this book, if one exists.
  final LoanModel? activeLoan;

  bool get hasEbook =>
      digitalResource?.isActive == true && digitalResource?.isEbook == true;

  int get availableCopies => inventory?.availableCopies ?? 0;

  bool get isAlreadyBorrowed => activeLoan != null;

  BookDetailsModel copyWith({
    BookModel? book,
    InventorySummaryModel? inventory,
    ShelfModel? shelf,
    DigitalResourceModel? digitalResource,
    bool? isSaved,
    LoanModel? activeLoan,
  }) {
    return BookDetailsModel(
      book: book ?? this.book,
      inventory: inventory ?? this.inventory,
      shelf: shelf ?? this.shelf,
      digitalResource: digitalResource ?? this.digitalResource,
      isSaved: isSaved ?? this.isSaved,
      activeLoan: activeLoan ?? this.activeLoan,
    );
  }

  factory BookDetailsModel.fromJson(Map<String, dynamic> json) {
    final Object? rawBook = json['book'];
    if (rawBook is! Map) {
      throw const FormatException('The response does not contain a book.');
    }

    return BookDetailsModel(
      book: BookModel.fromJson(Map<String, dynamic>.from(rawBook)),
      inventory: _parseOptionalMap(
        json['inventory'],
        InventorySummaryModel.fromJson,
      ),
      shelf: _parseOptionalMap(json['shelf'], ShelfModel.fromJson),
      digitalResource: _parseOptionalMap(
        json['digital_resource'],
        DigitalResourceModel.fromJson,
      ),
      isSaved: _parseBool(json['is_saved']),
      activeLoan: _parseOptionalMap(json['active_loan'], LoanModel.fromJson),
    );
  }

  static bool _parseBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return value?.toString().toLowerCase() == 'true';
  }

  static T? _parseOptionalMap<T>(
    Object? value,
    T Function(Map<String, dynamic>) parser,
  ) {
    if (value == null) {
      return null;
    }

    if (value is! Map) {
      throw const FormatException('A related record has an invalid format.');
    }

    return parser(Map<String, dynamic>.from(value));
  }
}

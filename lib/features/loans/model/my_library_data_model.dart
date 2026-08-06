class MyLibraryDataModel {
  const MyLibraryDataModel({
    required this.summary,
    required this.loans,
    required this.fines,
  });

  final MyLibrarySummary summary;
  final List<MyLibraryLoanItem> loans;
  final List<MyLibraryFineItem> fines;

  factory MyLibraryDataModel.fromJson(Map<String, dynamic> json) {
    final Object? rawSummary = json['summary'];
    final Object? rawLoans = json['loans'];
    final Object? rawFines = json['fines'];

    if (rawSummary is! Map) {
      throw const FormatException('My Library response has no summary.');
    }

    if (rawLoans is! List || rawFines is! List) {
      throw const FormatException(
        'My Library response has invalid loans or fines data.',
      );
    }

    return MyLibraryDataModel(
      summary: MyLibrarySummary.fromJson(
        Map<String, dynamic>.from(rawSummary),
      ),
      loans: rawLoans
          .map(
            (Object? item) => MyLibraryLoanItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
      fines: rawFines
          .map(
            (Object? item) => MyLibraryFineItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
    );
  }
}

class MyLibrarySummary {
  const MyLibrarySummary({
    required this.currentLoans,
    required this.dueSoon,
    required this.unpaidFine,
  });

  final int currentLoans;
  final int dueSoon;
  final double unpaidFine;

  factory MyLibrarySummary.fromJson(Map<String, dynamic> json) {
    return MyLibrarySummary(
      currentLoans: _readInt(json['current_loans']),
      dueSoon: _readInt(json['due_soon']),
      unpaidFine: _readDouble(json['unpaid_fine']),
    );
  }
}

class MyLibraryLoanItem {
  const MyLibraryLoanItem({
    required this.loanId,
    required this.bookId,
    required this.loanType,
    required this.borrowedAt,
    required this.dueAt,
    this.returnedAt,
    required this.loanStatus,
    required this.renewalCount,
    required this.title,
    required this.author,
    required this.isbn,
    this.coverImagePath,
    this.progressPercentage,
    this.lastPosition,
  });

  final String loanId;
  final String bookId;
  final String loanType;
  final DateTime borrowedAt;
  final DateTime dueAt;
  final DateTime? returnedAt;
  final String loanStatus;
  final int renewalCount;
  final String title;
  final String author;
  final String isbn;
  final String? coverImagePath;
  final double? progressPercentage;
  final String? lastPosition;

  bool get isPhysical => loanType == 'physical';
  bool get isDigital => loanType == 'digital';
  bool get isReturned => loanStatus == 'returned';
  bool get isOverdue => loanStatus == 'overdue';

  factory MyLibraryLoanItem.fromJson(Map<String, dynamic> json) {
    return MyLibraryLoanItem(
      loanId: _readString(json['loan_id']),
      bookId: _readString(json['book_id']),
      loanType: _readString(json['loan_type']),
      borrowedAt: _readDateTime(json['borrowed_at']),
      dueAt: _readDateTime(json['due_at']),
      returnedAt: _readOptionalDateTime(json['returned_at']),
      loanStatus: _readString(json['loan_status']),
      renewalCount: _readInt(json['renewal_count']),
      title: _readString(json['title']),
      author: _readString(json['author']),
      isbn: _readString(json['isbn']),
      coverImagePath: _readOptionalString(json['cover_image_path']),
      progressPercentage: _readOptionalDouble(json['progress_percentage']),
      lastPosition: _readOptionalString(json['last_position']),
    );
  }
}

class MyLibraryFineItem {
  const MyLibraryFineItem({
    required this.fineId,
    required this.loanId,
    required this.amount,
    required this.reason,
    required this.status,
    required this.issuedAt,
    required this.bookTitle,
  });

  final String fineId;
  final String loanId;
  final double amount;
  final String reason;
  final String status;
  final DateTime issuedAt;
  final String bookTitle;

  bool get isPending => status == 'pending';

  factory MyLibraryFineItem.fromJson(Map<String, dynamic> json) {
    return MyLibraryFineItem(
      fineId: _readString(json['fine_id']),
      loanId: _readString(json['loan_id']),
      amount: _readDouble(json['amount']),
      reason: _readString(json['fine_reason']),
      status: _readString(json['fine_status']),
      issuedAt: _readDateTime(json['issued_at']),
      bookTitle: _readString(json['book_title']),
    );
  }
}

String _readString(Object? value) {
  final String text = value?.toString().trim() ?? '';
  if (text.isEmpty) {
    throw const FormatException('A required My Library field is empty.');
  }
  return text;
}

String? _readOptionalString(Object? value) {
  final String text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _readDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double? _readOptionalDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime _readDateTime(Object? value) {
  final DateTime? parsed = DateTime.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw const FormatException('A My Library date is invalid.');
  }
  return parsed;
}

DateTime? _readOptionalDateTime(Object? value) {
  if (value == null || value.toString().trim().isEmpty) return null;
  return DateTime.tryParse(value.toString());
}

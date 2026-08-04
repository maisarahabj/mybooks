import '../../../core/utils/json_parsers.dart';

/// Read-only model for the INVENTORY_SUMMARY database view/query.
///
/// Availability is calculated from PHYSICAL_COPY.copy_status rather than being
/// stored in BOOK.
class InventorySummaryModel {
  const InventorySummaryModel({
    required this.bookId,
    required this.title,
    required this.category,
    required this.totalCopies,
    required this.availableCopies,
    required this.onLoanCopies,
    required this.maintenanceCopies,
    required this.damagedCopies,
    required this.lostCopies,
  });

  final String bookId;
  final String title;
  final String category;
  final int totalCopies;
  final int availableCopies;
  final int onLoanCopies;
  final int maintenanceCopies;
  final int damagedCopies;
  final int lostCopies;

  bool get hasAvailableCopy => availableCopies > 0;

  int get calculatedTotal =>
      availableCopies +
      onLoanCopies +
      maintenanceCopies +
      damagedCopies +
      lostCopies;

  factory InventorySummaryModel.fromJson(Map<String, dynamic> json) {
    final model = InventorySummaryModel(
      bookId: JsonParsers.requiredString(json, 'book_id'),
      title: JsonParsers.requiredString(json, 'title'),
      category: JsonParsers.requiredString(json, 'category'),
      totalCopies: JsonParsers.requiredInt(json, 'total_copies'),
      availableCopies: JsonParsers.requiredInt(
        json,
        'available_copies',
      ),
      onLoanCopies: JsonParsers.requiredInt(json, 'on_loan_copies'),
      maintenanceCopies: JsonParsers.requiredInt(
        json,
        'maintenance_copies',
      ),
      damagedCopies: JsonParsers.requiredInt(json, 'damaged_copies'),
      lostCopies: JsonParsers.requiredInt(json, 'lost_copies'),
    );

    if (model.totalCopies != model.calculatedTotal) {
      throw const FormatException(
        'total_copies does not match the sum of copy-status counts.',
      );
    }

    return model;
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'title': title,
      'category': category,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
      'on_loan_copies': onLoanCopies,
      'maintenance_copies': maintenanceCopies,
      'damaged_copies': damagedCopies,
      'lost_copies': lostCopies,
    };
  }
}

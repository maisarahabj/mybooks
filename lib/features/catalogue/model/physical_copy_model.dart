import '../../../core/utils/json_parsers.dart';

class PhysicalCopyStatus {
  PhysicalCopyStatus._();

  static const String available = 'available';
  static const String onLoan = 'on_loan';
  static const String maintenance = 'maintenance';
  static const String damaged = 'damaged';
  static const String lost = 'lost';

  static const Set<String> supportedValues = {
    available,
    onLoan,
    maintenance,
    damaged,
    lost,
  };
}

class PhysicalCopyModel {
  const PhysicalCopyModel({
    required this.physicalCopyId,
    required this.bookId,
    required this.shelfId,
    required this.qrCode,
    required this.copyStatus,
    required this.acquiredDate,
  });

  final String physicalCopyId;
  final String bookId;
  final String shelfId;
  final String qrCode;
  final String copyStatus;
  final DateTime acquiredDate;

  bool get isAvailable => copyStatus == PhysicalCopyStatus.available;
  bool get isOnLoan => copyStatus == PhysicalCopyStatus.onLoan;

  factory PhysicalCopyModel.fromJson(Map<String, dynamic> json) {
    final copyStatus = JsonParsers.requiredString(json, 'copy_status');

    if (!PhysicalCopyStatus.supportedValues.contains(copyStatus)) {
      throw FormatException('Unsupported copy_status: $copyStatus');
    }

    return PhysicalCopyModel(
      physicalCopyId: JsonParsers.requiredString(
        json,
        'physical_copy_id',
      ),
      bookId: JsonParsers.requiredString(json, 'book_id'),
      shelfId: JsonParsers.requiredString(json, 'shelf_id'),
      qrCode: JsonParsers.requiredString(json, 'qr_code'),
      copyStatus: copyStatus,
      acquiredDate: JsonParsers.requiredDateTime(
        json,
        'acquired_date',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'physical_copy_id': physicalCopyId,
      'book_id': bookId,
      'shelf_id': shelfId,
      'qr_code': qrCode,
      'copy_status': copyStatus,
      'acquired_date': JsonParsers.toDateOnly(acquiredDate),
    };
  }
}

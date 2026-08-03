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

  factory PhysicalCopyModel.fromJson(Map<String, dynamic> json) {
    return PhysicalCopyModel(
      physicalCopyId: json['physical_copy_id'].toString(),
      bookId: json['book_id'].toString(),
      shelfId: json['shelf_id'].toString(),
      qrCode: json['qr_code'].toString(),
      copyStatus: json['copy_status'].toString(),
      acquiredDate: DateTime.parse(json['acquired_date'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'physical_copy_id': physicalCopyId,
    'book_id': bookId,
    'shelf_id': shelfId,
    'qr_code': qrCode,
    'copy_status': copyStatus,
    'acquired_date': acquiredDate.toIso8601String(),
  };
}

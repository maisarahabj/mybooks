class ShelfModel {
  const ShelfModel({
    required this.shelfId,
    required this.shelfCode,
    required this.sectionName,
    required this.floorNumber,
  });

  final String shelfId;
  final String shelfCode;
  final String sectionName;
  final int floorNumber;

  factory ShelfModel.fromJson(Map<String, dynamic> json) {
    return ShelfModel(
      shelfId: json['shelf_id'].toString(),
      shelfCode: json['shelf_code'].toString(),
      sectionName: json['section_name'].toString(),
      floorNumber: (json['floor_number'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'shelf_id': shelfId,
    'shelf_code': shelfCode,
    'section_name': sectionName,
    'floor_number': floorNumber,
  };
}

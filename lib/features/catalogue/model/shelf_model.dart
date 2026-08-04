import '../../../core/utils/json_parsers.dart';

class ShelfModel {
  const ShelfModel({
    required this.shelfId,
    required this.shelfCode,
    required this.sectionName,
    required this.floorNumber,
  }) : assert(floorNumber >= 0, 'floorNumber cannot be negative.');

  final String shelfId;
  final String shelfCode;
  final String sectionName;
  final int floorNumber;

  factory ShelfModel.fromJson(Map<String, dynamic> json) {
    final floorNumber = JsonParsers.requiredInt(json, 'floor_number');

    if (floorNumber < 0) {
      throw const FormatException('floor_number cannot be negative.');
    }

    return ShelfModel(
      shelfId: JsonParsers.requiredString(json, 'shelf_id'),
      shelfCode: JsonParsers.requiredString(json, 'shelf_code'),
      sectionName: JsonParsers.requiredString(json, 'section_name'),
      floorNumber: floorNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shelf_id': shelfId,
      'shelf_code': shelfCode,
      'section_name': sectionName,
      'floor_number': floorNumber,
    };
  }
}

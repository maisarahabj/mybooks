import '../../../core/utils/json_parsers.dart';

class DigitalResourceModel {
  const DigitalResourceModel({
    required this.digitalResourceId,
    required this.bookId,
    required this.resourceType,
    required this.fileFormat,
    required this.resourcePath,
    required this.licenceLimit,
    required this.resourceStatus,
  }) : assert(licenceLimit > 0, 'licenceLimit must be greater than zero.');

  static const String ebookType = 'ebook';
  static const String activeStatus = 'active';

  final String digitalResourceId;
  final String bookId;
  final String resourceType;
  final String fileFormat;
  final String resourcePath;
  final int licenceLimit;
  final String resourceStatus;

  bool get isActive => resourceStatus == activeStatus;
  bool get isEbook => resourceType == ebookType;

  factory DigitalResourceModel.fromJson(Map<String, dynamic> json) {
    final licenceLimit = JsonParsers.requiredInt(json, 'licence_limit');

    if (licenceLimit <= 0) {
      throw const FormatException(
        'licence_limit must be greater than zero.',
      );
    }

    return DigitalResourceModel(
      digitalResourceId: JsonParsers.requiredString(
        json,
        'digital_resource_id',
      ),
      bookId: JsonParsers.requiredString(json, 'book_id'),
      resourceType: JsonParsers.requiredString(json, 'resource_type'),
      fileFormat: JsonParsers.requiredString(json, 'file_format'),
      resourcePath: JsonParsers.requiredString(json, 'resource_path'),
      licenceLimit: licenceLimit,
      resourceStatus: JsonParsers.requiredString(
        json,
        'resource_status',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'digital_resource_id': digitalResourceId,
      'book_id': bookId,
      'resource_type': resourceType,
      'file_format': fileFormat,
      'resource_path': resourcePath,
      'licence_limit': licenceLimit,
      'resource_status': resourceStatus,
    };
  }
}

class DigitalResourceModel {
  const DigitalResourceModel({
    required this.digitalResourceId,
    required this.bookId,
    required this.resourceType,
    required this.fileFormat,
    required this.resourcePath,
    required this.licenceLimit,
    required this.resourceStatus,
  });

  final String digitalResourceId;
  final String bookId;
  final String resourceType;
  final String fileFormat;
  final String resourcePath;
  final int licenceLimit;
  final String resourceStatus;

  factory DigitalResourceModel.fromJson(Map<String, dynamic> json) {
    return DigitalResourceModel(
      digitalResourceId: json['digital_resource_id'].toString(),
      bookId: json['book_id'].toString(),
      resourceType: json['resource_type'].toString(),
      fileFormat: json['file_format'].toString(),
      resourcePath: json['resource_path'].toString(),
      licenceLimit: (json['licence_limit'] as num).toInt(),
      resourceStatus: json['resource_status'].toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'digital_resource_id': digitalResourceId,
    'book_id': bookId,
    'resource_type': resourceType,
    'file_format': fileFormat,
    'resource_path': resourcePath,
    'licence_limit': licenceLimit,
    'resource_status': resourceStatus,
  };
}

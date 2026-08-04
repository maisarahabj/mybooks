import '../../../core/utils/json_parsers.dart';

class LoanType {
  LoanType._();

  static const String physical = 'physical';
  static const String digital = 'digital';

  static const Set<String> supportedValues = {
    physical,
    digital,
  };
}

class LoanStatus {
  LoanStatus._();

  static const String active = 'active';
  static const String overdue = 'overdue';
  static const String returned = 'returned';

  static const Set<String> supportedValues = {
    active,
    overdue,
    returned,
  };
}

class LoanModel {
  const LoanModel({
    required this.loanId,
    required this.userId,
    this.physicalCopyId,
    this.digitalResourceId,
    required this.loanType,
    required this.borrowedAt,
    required this.dueAt,
    this.returnedAt,
    required this.loanStatus,
    required this.renewalCount,
  }) : assert(
         (physicalCopyId == null) != (digitalResourceId == null),
         'A loan must reference exactly one resource.',
       ),
       assert(
         renewalCount >= 0,
         'renewalCount cannot be negative.',
       );

  final String loanId;
  final String userId;
  final String? physicalCopyId;
  final String? digitalResourceId;
  final String loanType;
  final DateTime borrowedAt;
  final DateTime dueAt;
  final DateTime? returnedAt;
  final String loanStatus;
  final int renewalCount;

  bool get isPhysical => loanType == LoanType.physical;
  bool get isDigital => loanType == LoanType.digital;
  bool get isActive => loanStatus == LoanStatus.active;
  bool get isOverdue => loanStatus == LoanStatus.overdue;
  bool get isReturned => loanStatus == LoanStatus.returned;

  String get resourceId => physicalCopyId ?? digitalResourceId!;

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    final physicalCopyId = JsonParsers.optionalString(
      json,
      'physical_copy_id',
    );
    final digitalResourceId = JsonParsers.optionalString(
      json,
      'digital_resource_id',
    );
    final loanType = JsonParsers.requiredString(json, 'loan_type');
    final loanStatus = JsonParsers.requiredString(json, 'loan_status');
    final renewalCount = JsonParsers.requiredInt(json, 'renewal_count');

    if ((physicalCopyId == null) == (digitalResourceId == null)) {
      throw const FormatException(
        'A loan must reference exactly one of physical_copy_id or '
        'digital_resource_id.',
      );
    }

    if (!LoanType.supportedValues.contains(loanType)) {
      throw FormatException('Unsupported loan_type: $loanType');
    }

    if (!LoanStatus.supportedValues.contains(loanStatus)) {
      throw FormatException('Unsupported loan_status: $loanStatus');
    }

    if (loanType == LoanType.physical && physicalCopyId == null) {
      throw const FormatException(
        'A physical loan must contain physical_copy_id.',
      );
    }

    if (loanType == LoanType.digital && digitalResourceId == null) {
      throw const FormatException(
        'A digital loan must contain digital_resource_id.',
      );
    }

    if (renewalCount < 0) {
      throw const FormatException(
        'renewal_count cannot be negative.',
      );
    }

    return LoanModel(
      loanId: JsonParsers.requiredString(json, 'loan_id'),
      userId: JsonParsers.requiredString(json, 'user_id'),
      physicalCopyId: physicalCopyId,
      digitalResourceId: digitalResourceId,
      loanType: loanType,
      borrowedAt: JsonParsers.requiredDateTime(json, 'borrowed_at'),
      dueAt: JsonParsers.requiredDateTime(json, 'due_at'),
      returnedAt: JsonParsers.optionalDateTime(json, 'returned_at'),
      loanStatus: loanStatus,
      renewalCount: renewalCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'loan_id': loanId,
      'user_id': userId,
      'physical_copy_id': physicalCopyId,
      'digital_resource_id': digitalResourceId,
      'loan_type': loanType,
      'borrowed_at': borrowedAt.toIso8601String(),
      'due_at': dueAt.toIso8601String(),
      'returned_at': returnedAt?.toIso8601String(),
      'loan_status': loanStatus,
      'renewal_count': renewalCount,
    };
  }
}

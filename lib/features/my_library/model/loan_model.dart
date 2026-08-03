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
  });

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

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    return LoanModel(
      loanId: json['loan_id'].toString(),
      userId: json['user_id'].toString(),
      physicalCopyId: json['physical_copy_id']?.toString(),
      digitalResourceId: json['digital_resource_id']?.toString(),
      loanType: json['loan_type'].toString(),
      borrowedAt: DateTime.parse(json['borrowed_at'].toString()),
      dueAt: DateTime.parse(json['due_at'].toString()),
      returnedAt: json['returned_at'] == null
          ? null
          : DateTime.parse(json['returned_at'].toString()),
      loanStatus: json['loan_status'].toString(),
      renewalCount: (json['renewal_count'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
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

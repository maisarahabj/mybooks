class FineModel {
  const FineModel({
    required this.fineId,
    required this.loanId,
    required this.amount,
    required this.fineReason,
    required this.fineStatus,
    required this.issuedAt,
    this.paidAt,
  });

  final String fineId;
  final String loanId;
  final double amount;
  final String fineReason;
  final String fineStatus;
  final DateTime issuedAt;
  final DateTime? paidAt;

  factory FineModel.fromJson(Map<String, dynamic> json) {
    return FineModel(
      fineId: json['fine_id'].toString(),
      loanId: json['loan_id'].toString(),
      amount: (json['amount'] as num).toDouble(),
      fineReason: json['fine_reason'].toString(),
      fineStatus: json['fine_status'].toString(),
      issuedAt: DateTime.parse(json['issued_at'].toString()),
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.parse(json['paid_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'fine_id': fineId,
    'loan_id': loanId,
    'amount': amount,
    'fine_reason': fineReason,
    'fine_status': fineStatus,
    'issued_at': issuedAt.toIso8601String(),
    'paid_at': paidAt?.toIso8601String(),
  };
}

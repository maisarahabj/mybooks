import '../../../core/utils/json_parsers.dart';

class FineModel {
  const FineModel({
    required this.fineId,
    required this.loanId,
    required this.amount,
    required this.fineReason,
    required this.fineStatus,
    required this.issuedAt,
    this.paidAt,
  }) : assert(amount >= 0, 'amount cannot be negative.');

  static const String pendingStatus = 'pending';

  final String fineId;
  final String loanId;
  final double amount;
  final String fineReason;
  final String fineStatus;
  final DateTime issuedAt;
  final DateTime? paidAt;

  bool get isPending => fineStatus == pendingStatus;
  bool get isPaid => paidAt != null;

  factory FineModel.fromJson(Map<String, dynamic> json) {
    final amount = JsonParsers.requiredDouble(json, 'amount');

    if (amount < 0) {
      throw const FormatException('amount cannot be negative.');
    }

    return FineModel(
      fineId: JsonParsers.requiredString(json, 'fine_id'),
      loanId: JsonParsers.requiredString(json, 'loan_id'),
      amount: amount,
      fineReason: JsonParsers.requiredString(json, 'fine_reason'),
      fineStatus: JsonParsers.requiredString(json, 'fine_status'),
      issuedAt: JsonParsers.requiredDateTime(json, 'issued_at'),
      paidAt: JsonParsers.optionalDateTime(json, 'paid_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fine_id': fineId,
      'loan_id': loanId,
      'amount': amount,
      'fine_reason': fineReason,
      'fine_status': fineStatus,
      'issued_at': issuedAt.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
    };
  }
}

import '../../../core/utils/json_parsers.dart';

class ReadingProgressModel {
  const ReadingProgressModel({
    required this.progressId,
    required this.loanId,
    required this.progressPercentage,
    required this.lastPosition,
    required this.updatedAt,
  }) : assert(
         progressPercentage >= 0 && progressPercentage <= 100,
         'progressPercentage must be between 0 and 100.',
       );

  final String progressId;
  final String loanId;
  final double progressPercentage;
  final String lastPosition;
  final DateTime updatedAt;

  bool get isCompleted => progressPercentage >= 100;

  factory ReadingProgressModel.fromJson(Map<String, dynamic> json) {
    final percentage = JsonParsers.requiredDouble(
      json,
      'progress_percentage',
    );

    if (percentage < 0 || percentage > 100) {
      throw const FormatException(
        'progress_percentage must be between 0 and 100.',
      );
    }

    return ReadingProgressModel(
      progressId: JsonParsers.requiredString(json, 'progress_id'),
      loanId: JsonParsers.requiredString(json, 'loan_id'),
      progressPercentage: percentage,
      lastPosition: JsonParsers.requiredString(json, 'last_position'),
      updatedAt: JsonParsers.requiredDateTime(json, 'updated_at'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'progress_id': progressId,
      'loan_id': loanId,
      'progress_percentage': progressPercentage,
      'last_position': lastPosition,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
